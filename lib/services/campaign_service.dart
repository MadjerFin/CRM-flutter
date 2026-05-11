import '../models/campaign_model.dart';
import 'api_service.dart';

class CampaignService {
  static Future<List<CampaignModel>> getCampaigns() async {
    final res = await ApiService.get('/campaigns');
    return (res['data'] as List).map((e) => CampaignModel.fromJson(e)).toList();
  }

  static Future<CampaignModel> createCampaign({
    required String title, required String body,
    required String type, required int segmentId,
  }) async {
    final res = await ApiService.post('/campaigns', {
      'title': title, 'body': body, 'type': type, 'segmentId': segmentId,
    });
    return CampaignModel.fromJson(res['data']);
  }

  static Future<CampaignModel> sendCampaign(int id) async {
    final res = await ApiService.post('/campaigns/$id/send', {});
    return CampaignModel.fromJson(res['data']);
  }
}
