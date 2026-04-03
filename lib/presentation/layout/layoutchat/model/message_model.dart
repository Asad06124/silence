// lib/presentation/layout/layoutchat/model/message_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String text;
  final String type;
  final DateTime timestamp;
  final bool isRead;
  final String? iconIdentifier;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    required this.type,
    required this.timestamp,
    required this.isRead,
    this.iconIdentifier,
  });

  /// Use this everywhere
  factory MessageModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>? ?? {};
    return MessageModel(
      id: doc.id,
      senderId: d['senderId'] ?? '',
      text: d['text'] ?? '',
      type: d['type'] ?? 'text',
      timestamp: (d['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: d['isRead'] == true,
      
    );
  }

  Map<String, dynamic> toJson() => {
        'senderId': senderId,
        'text': text,
        'type': type,
        'timestamp': Timestamp.fromDate(timestamp),
        'isRead': isRead,
        'iconIdentifier': iconIdentifier,
      };
}
