import '../models/client_model.dart';
import 'api_service.dart';

class ClientService {
  static Future<List<ClientModel>> getClients({String? status, String? segmentId, String? tag}) async {
    var path = '/crm/clients?';
    if (status != null) path += 'status=$status&';
    if (segmentId != null) path += 'segmentId=$segmentId&';
    if (tag != null) path += 'tag=$tag&';
    final res = await ApiService.get(path);
    return (res['data'] as List).map((e) => ClientModel.fromJson(e)).toList();
  }

  static Future<Map<String, dynamic>> getProfile360(String clientId) async {
    final res = await ApiService.get('/crm/clients/$clientId/profile360');
    return res['data'];
  }

  static Future<void> updateClient(String id, Map<String, dynamic> data) async {
    await ApiService.put('/crm/clients/$id', data);
  }

  static Future<void> addAnnotation(String clientId, String content) async {
    await ApiService.post('/crm/clients/$clientId/annotations', {'content': content});
  }
}
