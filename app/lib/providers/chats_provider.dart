import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class Chat {
  final int id;
  final String name;
  final String? avatarUrl;
  final String lastMessage;
  final String time;
  final int unreadCount;

  Chat({
    required this.id,
    required this.name,
    this.avatarUrl,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'],
      name: json['name'],
      avatarUrl: json['avatar_url'],
      lastMessage: json['last_message'] ?? '',
      time: json['updated_at'] != null 
        ? DateTime.parse(json['updated_at']).toString().substring(11, 16)
        : '',
      unreadCount: json['unread_count'] ?? 0,
    );
  }
}

class ChatsProvider with ChangeNotifier {
  final ApiService _api = ApiService();
  List<Chat> _chats = [];
  bool _loading = false;

  List<Chat> get chats => _chats;
  bool get loading => _loading;

  Future<void> loadChats(String messenger) async {
    _loading = true;
    notifyListeners();

    try {
      final data = await _api.getChats(messenger);
      _chats = data.map((e) => Chat.fromJson(e)).toList();
    } catch (e) {
      _chats = [];
    }

    _loading = false;
    notifyListeners();
  }
}
