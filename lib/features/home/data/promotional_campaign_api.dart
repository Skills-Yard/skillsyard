import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exception.dart';
import '../models/promotional_campaign.dart';

class PromotionalCampaignApi {
  PromotionalCampaignApi(this._dio);

  final Dio _dio;

  Future<List<PromotionalCampaign>> fetchCampaigns() async {
    try {
      final response = await _dio.get(ApiEndpoints.promotionalCampaign);
      final list = response.data['data'] as List<dynamic>? ?? [];
      return list.map((e) => PromotionalCampaign.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
