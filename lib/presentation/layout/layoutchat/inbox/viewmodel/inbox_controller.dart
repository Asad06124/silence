import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:silence/core/repositories/chat_repository.dart';
import 'package:silence/presentation/layout/layoutchat/model/chat_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/user_model.dart';

class InboxController extends GetxController {
  final ChatRepository _repo = ChatRepository();
  ChatRepository get repo => _repo;

  // ✅ Inbox + Archive Lists
  final RxList<ChatModel> chats = <ChatModel>[].obs;
  final RxList<ChatModel> archivedChats = <ChatModel>[].obs;

  // ✅ Filtered lists (based on search)
  final RxList<ChatModel> filteredChats = <ChatModel>[].obs;
  final RxList<ChatModel> filteredArchivedChats = <ChatModel>[].obs;

  // ✅ Other states
  final RxMap<String, AppUser> userProfiles = <String, AppUser>{}.obs;
  final RxBool isLoading = true.obs;
  final RxString searchQuery = ''.obs;

  StreamSubscription<List<ChatModel>>? _inboxSub;
  StreamSubscription<List<ChatModel>>? _archiveSub;

  @override
  void onInit() {
    super.onInit();
    _listenInbox();
    _listenArchive();

    // 🔍 Re-filter when search query changes
    searchQuery.listen((query) => _filterChats(query));
  }

  void _listenInbox() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _inboxSub?.cancel();
    _inboxSub = _repo.inboxStream().listen((list) {
      chats.assignAll(list);
      _filterChats(searchQuery.value);
      _updateUserProfiles(list);
      isLoading.value = false;
    });
  }

  void _listenArchive() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _archiveSub?.cancel();
    _archiveSub = _repo.archiveStream().listen((list) {
      archivedChats.assignAll(list);
      _filterChats(searchQuery.value);
      _updateUserProfiles(list);
    });
  }

  /// 🧠 Update local cache of user profiles
  void _updateUserProfiles(List<ChatModel> chatList) {
    for (var chat in chatList) {
      final otherId = chat.participants.firstWhere(
        (id) => id != _repo.currentUid,
        orElse: () => '',
      );
      if (otherId.isNotEmpty && !userProfiles.containsKey(otherId)) {
        _repo.otherUserStream(otherId).listen((user) {
          userProfiles[otherId] = user;
        });
      }
    }
  }

  /// 🔍 Filters chats in real-time for both inbox & archive
  void _filterChats(String query) {
    if (query.isEmpty) {
      filteredChats.assignAll(chats);
      filteredArchivedChats.assignAll(archivedChats);
    } else {
      final q = query.toLowerCase();
      filteredChats.assignAll(
        chats.where((chat) {
          final otherId = chat.participants.firstWhere((id) => id != _repo.currentUid);
          final userName = userProfiles[otherId]?.name.toLowerCase() ?? '';
          return userName.contains(q);
        }).toList(),
      );

      filteredArchivedChats.assignAll(
        archivedChats.where((chat) {
          final otherId = chat.participants.firstWhere((id) => id != _repo.currentUid);
          final userName = userProfiles[otherId]?.name.toLowerCase() ?? '';
          return userName.contains(q);
        }).toList(),
      );
    }
  }

  void updateSearch(String query) {
    searchQuery.value = query;
  }

  /// 🔄 Move a chat to archive (and remove from inbox automatically)
  Future<void> archiveChat(String otherUid) async {
    await _repo.archiveChat(otherUid);
    // The inbox stream will auto-update (Firestore real-time listener)
  }

  /// 🔄 Move a chat back to inbox
  Future<void> unarchiveChat(String otherUid) async {
    await _repo.unarchiveChat(otherUid);
    // Archive stream auto-updates
  }

  /// 🧩 Data migration utility (unchanged)
  Future<void> migrateStatuses() async {
    final statuses = await FirebaseFirestore.instance.collection('statuses').get();
    final batch = FirebaseFirestore.instance.batch();

    for (var doc in statuses.docs) {
      if (!doc.data().containsKey('viewedBy')) {
        batch.update(doc.reference, {'viewedBy': [], 'likes': []});
        print('   - [Migration] Added viewedBy and likes to status ${doc.id}');
      }
    }

    await batch.commit();
    print('✅ [Migration] Added viewedBy and likes to all statuses');
  }

  @override
  void onClose() {
    _inboxSub?.cancel();
    _archiveSub?.cancel();
    super.onClose();
  }
}
