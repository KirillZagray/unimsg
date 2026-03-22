import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  final _dio = Dio(BaseOptions(
    baseUrl: 'https://api.unimsg.ru',
    connectTimeout: Duration(seconds: 10),
    receiveTimeout: Duration(seconds: 10),
  ));

  final _storage = FlutterSecureStorage();

  ApiService() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
    ));
  }

  // Auth
  Future<void> sendCode(String phone) async {
    await _dio.post('/auth/send-code', data: {'phone': phone});
  }

  Future<String> verifyCode(String phone, String code) async {
    final response = await _dio.post('/auth/verify', data: {
      'phone': phone,
      'code': code,
    });
    final token = response.data['token'];
    await _storage.write(key: 'auth_token', value: token);
    return token;
  }

  Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
  }

  // Chats
  Future<List<dynamic>> getChats(String messenger) async {
    final response = await _dio.get('/api/chats', queryParameters: {
      'messenger': messenger,
    });
    return response.data;
  }

  // Messages
  Future<List<dynamic>> getMessages(String chatId) async {
    final response = await _dio.get('/api/messages/$chatId');
    return response.data;
  }

  // Send message
  Future<void> sendMessage(String messenger, String chatId, String text) async {
    await _dio.post('/api/send', data: {
      'messenger': messenger,
      'chat_id': chatId,
      'text': text,
    });
  }
}
