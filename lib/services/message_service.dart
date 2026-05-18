import '../models/message_model.dart';
import 'api_service.dart';

class MessageService {
  static Future<MessageModel> sendMessage({
    String? receiverId, String? segmentId,
    required String content, String type = 'TEXT', String? deeplink,
  }) async {
    final res = await ApiService.post('/messages', {
      if (receiverId != null) 'receiverId': receiverId,
      if (segmentId != null) 'segmentId': segmentId,
      'content': content, 'type': type,
      if (deeplink != null) 'deeplink': deeplink,
    });
    return MessageModel.fromJson(res['data']);
  }

  static Future<List<MessageModel>> getConversation(String userId) async {
    final res = await ApiService.get('/messages/conversation/$userId');
    return (res['data'] as List).map((e) => MessageModel.fromJson(e)).toList();
  }

  static Future<void> markAsRead(String messageId) async {
    await ApiService.patch('/messages/$messageId/status?status=READ');
  }
}
