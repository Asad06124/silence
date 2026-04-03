import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logger/logger.dart';
import 'package:silence/core/repositories/chat_repository.dart';
import 'package:silence/presentation/contacts/model/contact_model.dart';
import 'dart:async';

class SearchController extends GetxController {
  final ChatRepository _chatRepository = ChatRepository();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Logger _logger = Logger();

  // Reactive search query
  final searchQuery = ''.obs;

  // Reactive lists for search results
  final peopleResults = <ContactModel>[].obs;
  final chatResults = <Map<String, dynamic>>[].obs;

  // Current user ID
  String? get currentUserId {
    final userId = _chatRepository.currentUid ?? _auth.currentUser?.uid ?? GetStorage().read('userId');
    _logger.d('Current user ID: $userId');
    return userId;
  }

  // Debounce timer for search
  Timer? _debounceTimer;

  @override
  void onInit() {
    super.onInit();
    _logger.i('SearchController initialized');
    GetStorage.init().then((_) => _logger.i('GetStorage initialized'));
    debounce(
      searchQuery,
      (String query) => _fetchSearchResults(query),
      time: const Duration(milliseconds: 300),
    );
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    _logger.i('SearchController closed');
    super.onClose();
  }

  // Update search query
  void updateSearchQuery(String query) {
    _logger.i('Search query updated: "$query"');
    searchQuery.value = query;
  }

  // Fetch search results from Firestore
  Future<void> _fetchSearchResults(String query) async {
    _logger.i('Fetching search results for query: "$query"');
    
    if (query.isEmpty) {
      _logger.w('Query is empty, clearing results');
      peopleResults.clear();
      chatResults.clear();
      return;
    }

    try {
      final lowerQuery = query.toLowerCase();
      _logger.d('Lowercased query: "$lowerQuery"');

      // Fetch users matching the name
      _logger.d('Querying Firestore users collection for name containing: "$lowerQuery"');
      final userQuery = await _firestore.collection('users').get();
      final users = userQuery.docs.map((doc) {
        final data = doc.data();
        return ContactModel(
          name: data['name'] ?? '',
          phoneNumber: data['phoneNumber'] ?? '',
          imageUrl: data['profileImage'] ?? '',
          initials: data['name']?.isNotEmpty == true ? data['name'][0].toUpperCase() : '?',
          isRegistered: true,
        );
      }).where((contact) => contact.name.toLowerCase().contains(lowerQuery)).toList();

      _logger.i('Found ${users.length} users matching query: ${users.map((u) => u.name).toList()}');
      peopleResults.assignAll(users);

      // Fetch chats for the current user
      final userId = currentUserId;
      if (userId == null) {
        _logger.e('Current user ID is null, cannot fetch chats');
        return;
      }
      _logger.d('Current user ID: $userId');

      _logger.d('Querying Firestore chats collection for user: $userId');
      final chatQuery = await _firestore
          .collection('chats')
          .where('participants', arrayContains: userId)
          .get();

      final chats = <Map<String, dynamic>>[];
      for (var doc in chatQuery.docs) {
        final data = doc.data();
        _logger.d('Processing chat document: ${doc.id}, data: $data');
        final participants = List<String>.from(data['participants'] ?? []);
        final otherUserId = participants.firstWhere((id) => id != userId, orElse: () => '');

        if (otherUserId.isEmpty) {
          _logger.w('No other user ID found for chat: ${doc.id}');
          continue;
        }

        // Fetch other user's data
        _logger.d('Fetching user data for ID: $otherUserId');
        final userDoc = await _firestore.collection('users').doc(otherUserId).get();
        final userData = userDoc.data();
        if (userData == null) {
          _logger.w('No user data found for ID: $otherUserId');
          continue;
        }

        final name = userData['name']?.toString().toLowerCase() ?? '';
        final lastMessage = data['lastMessage']?.toString().toLowerCase() ?? '';

        // Include chat if name matches (even if lastMessage doesn't)
        if (name.contains(lowerQuery)) {
          final chatData = {
            'chatRoomId': doc.id,
            'otherUserId': otherUserId,
            'name': userData['name'] ?? '',
            'avatarPath': userData['profileImage'] ?? '',
            'isOnline': userData['isOnline'] ?? false,
            'message': data['lastMessage'] ?? '',
            'time': _formatTimestamp(data['lastMessageTime'] as Timestamp?),
            'unreadCount': (data['unread'] as Map?)?[userId] ?? 0,
          };
          chats.add(chatData);
          _logger.d('Chat added: ${chatData['name']} - ${chatData['message']}');
        }
      }

      _logger.i('Found ${chats.length} chats matching query: ${chats.map((c) => c['name']).toList()}');
      chatResults.assignAll(chats);
    } catch (e) {
      _logger.e('Error fetching search results: $e');
      Get.snackbar('Error', 'Failed to fetch search results: $e');
    }
  }

  // Format timestamp for display
  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return '';
    final date = timestamp.toDate();
    final now = DateTime.now();
    if (date.day == now.day && date.month == now.month && date.year == now.year) {
      return '${date.hour % 12}:${date.minute.toString().padLeft(2, '0')} ${date.hour >= 12 ? 'PM' : 'AM'}';
    } else if (date.year == now.year) {
      return '${date.day}/${date.month}';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  // Start a chat with a selected user
  Future<void> startChatWithUser(ContactModel user) async {
    try {
      _logger.i('Starting chat with user: ${user.name} (${user.phoneNumber})');
      final userId = currentUserId;
      if (userId == null) {
        _logger.e('Current user ID is null, cannot start chat');
        Get.snackbar('Error', 'User not logged in');
        return;
      }

      // Find the user’s ID by phone number
      _logger.d('Querying Firestore for user with phoneNumber: ${user.phoneNumber}');
      final userQuery = await _firestore
          .collection('users')
          .where('phoneNumber', isEqualTo: user.phoneNumber)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        _logger.w('No user found with phoneNumber: ${user.phoneNumber}');
        Get.snackbar('Error', 'User not found');
        return;
      }

      final otherUserId = userQuery.docs.first.id;
      _logger.d('Found user ID: $otherUserId');

      // Check for existing chat
      _logger.d('Checking for existing chat with users: $userId, $otherUserId');
      final chatQuery = await _firestore
          .collection('chats')
          .where('participants', arrayContains: userId)
          .get();

      String? chatRoomId;
      for (var doc in chatQuery.docs) {
        final participants = List<String>.from(doc.data()['participants'] ?? []);
        if (participants.contains(otherUserId)) {
          chatRoomId = doc.id;
          _logger.d('Found existing chat room: $chatRoomId, participants: $participants');
          break;
        }
      }

      if (chatRoomId != null) {
        // Navigate to existing chat
        _logger.i('Navigating to existing chat room: $chatRoomId');
        Get.toNamed('/chatscreen', arguments: {
          'otherUid': otherUserId,
          'name': user.name,
          'avatarPath': user.imageUrl,
        });
      } else {
        _logger.w('No existing chat found, attempting to create new chat');
        try {
          await _chatRepository.ensureChatWith(otherUserId);
          // Query again to get the new chat room ID
          final newChatQuery = await _firestore
              .collection('chats')
              .where('participants', arrayContains: userId)
              .get();

          for (var doc in newChatQuery.docs) {
            final participants = List<String>.from(doc.data()['participants'] ?? []);
            if (participants.contains(otherUserId)) {
              chatRoomId = doc.id;
              _logger.d('New chat room created: $chatRoomId, participants: $participants');
              break;
            }
          }

          if (chatRoomId != null) {
            _logger.i('Navigating to new chat room: $chatRoomId');
            Get.toNamed('/chatscreen', arguments: {
              'otherUid': otherUserId,
              'name': user.name,
              'avatarPath': user.imageUrl,
            });
          } else {
            _logger.w('Failed to find new chat room for user: ${user.phoneNumber}');
            Get.snackbar('Error', 'Failed to create chat');
          }
        } catch (e) {
          _logger.e('Error creating chat with ensureChatWith: $e');
          Get.snackbar('Error', 'Failed to create chat: $e');
        }
      }
    } catch (e) {
      _logger.e('Error starting chat: $e');
      Get.snackbar('Error', 'Failed to start chat: $e');
    }
  }
}