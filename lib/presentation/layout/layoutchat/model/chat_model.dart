import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ChatModel {
  final String id;
  final List<String> participants;
  final String lastMessage;
  final DateTime? lastMessageTime;

  /// Optional maps for additional info like typing status, unread counts, etc.
  final Map<String, dynamic>? typing;
  final Map<String, dynamic>? unreadCounts;
  final Map<String, dynamic>? extra;

  /// 🔹 Locally used (not stored in Firestore) — for UI convenience
  final int unreadCount;

  ChatModel({
    required this.id,
    required this.participants,
    required this.lastMessage,
    this.lastMessageTime,
    this.typing,
    this.unreadCounts,
    this.extra,
    this.unreadCount = 0,
  });

  /// 🔹 Factory to create from Firestore
  factory ChatModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ChatModel(
      id: doc.id,
      participants: List<String>.from(data['participants'] ?? []),
      lastMessage: data['lastMessage'] ?? '',
      lastMessageTime: data['lastMessageTime'] != null
          ? (data['lastMessageTime'] as Timestamp).toDate()
          : null,
      typing: data['typing'] != null
          ? Map<String, dynamic>.from(data['typing'])
          : {},
      unreadCounts: data['unreadCounts'] != null
          ? Map<String, dynamic>.from(data['unreadCounts'])
          : {},
      extra: data['extra'] != null
          ? Map<String, dynamic>.from(data['extra'])
          : {},
      unreadCount: 0, // will be overridden in repo
    );
  }

  /// 🔹 Returns formatted time like "5:42 PM" or "Yesterday"
  String get lastMessageTimeString {
    if (lastMessageTime == null) return '';
    final now = DateTime.now();
    final diff = now.difference(lastMessageTime!);

    if (diff.inDays == 0) {
      return DateFormat('h:mm a').format(lastMessageTime!);
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return DateFormat('EEE').format(lastMessageTime!); // Mon, Tue
    } else {
      return DateFormat('dd/MM/yyyy').format(lastMessageTime!);
    }
  }

  /// 🔹 Return unread count for a specific user
  int unreadCountFor(String uid) {
    if (unreadCounts == null) return 0;
    final count = unreadCounts![uid];
    if (count is int) return count;
    return 0;
  }

  /// 🔹 Convert to map for writing to Firestore
  Map<String, dynamic> toMap() {
    return {
      'participants': participants,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime != null
          ? Timestamp.fromDate(lastMessageTime!)
          : FieldValue.serverTimestamp(),
      'typing': typing ?? {},
      'unreadCounts': unreadCounts ?? {},
      'extra': extra ?? {},
    };
  }

  /// 🔹 Add missing copyWith for flexibility
  ChatModel copyWith({
    String? id,
    List<String>? participants,
    String? lastMessage,
    DateTime? lastMessageTime,
    Map<String, dynamic>? typing,
    Map<String, dynamic>? unreadCounts,
    Map<String, dynamic>? extra,
    int? unreadCount,
  }) {
    return ChatModel(
      id: id ?? this.id,
      participants: participants ?? this.participants,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      typing: typing ?? this.typing,
      unreadCounts: unreadCounts ?? this.unreadCounts,
      extra: extra ?? this.extra,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
