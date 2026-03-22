import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class Message {
  final int id;
  final String text;
  final String senderName;
  final bool isIncoming;
  final String time;

  Message({
    required this.id,
    required this.text,
    required this.senderName,
    required this.isIncoming,
    required this.time,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      text: json['text'],
      senderName: json['sender_name'] ?? '',
      isIncoming: json['is_incoming'],
      time: json['created_at'] != null
        ? DateTime.parse(json['created_at']).toString().substring(11, 16)
        : '',
    );
  }
}

class MessagesProvider with ChangeNotifier {
  final ApiService _api = ApiService();
  List<Message> _messages = [];
  bool _loading = false;

  List<Message> get messages => _messages;
  bool get loading => _loading;

  Future<void> loadMessages(String chatId) async {
    _loading = true;
    notifyListeners();

    try {
      final data = await _api.getMessages(chatId);
      _messages = data.map((e) => Message.fromJson(e)).toList();
    } catch (e) {
      _messages = [];
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> sendMessage(String messenger, String chatId, String text) async {
    await _api.sendMessage(messenger, chatId, text);
    await loadMessages(chatId);
  }
}
