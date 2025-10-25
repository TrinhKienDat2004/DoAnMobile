import 'package:intl/intl.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String? imageUrl;
  final String text;
  final DateTime time;
  final bool isMe;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    this.imageUrl,
    required this.text,
    required this.time,
    required this.isMe,
  });

  String get formattedTime => DateFormat('HH:mm').format(time);

  factory MessageModel.fromJson(Map<String, dynamic> json, String myId) {
    return MessageModel(
      id: json['id'],
      senderId: json['senderId'],
      senderName: json['senderName'],
      imageUrl: json['imageUrl'],
      text: json['text'],
      time: DateTime.parse(json['time']),
      isMe: json['senderId'] == myId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderId': senderId,
        'senderName': senderName,
        'imageUrl': imageUrl,
        'text': text,
        'time': time.toIso8601String(),
      };
}