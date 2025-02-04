import 'package:crypto_alert/core/network/dio_client.dart';
import 'package:crypto_alert/data/models/plan.dart';
import 'package:crypto_alert/domain/repositories/plan_repository.dart';
import 'package:dio/dio.dart';

class PlanRepositoryImpl implements PlanRepository {
  final DioClient _dioClient;

  PlanRepositoryImpl(this._dioClient);

  @override
  Future<List<Plan>> getAllPlans() async {
    try {
      final response = await _dioClient.dio.get('/plans');
      return (response.data as List)
          .map((plan) => Plan.fromJson(plan))
          .toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message']);
    }
  }

  @override
  Future<Plan> getPlanById(String id) async {
    try {
      final response = await _dioClient.dio.get('/plans/$id');
      return Plan.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message']);
    }
  }
}
