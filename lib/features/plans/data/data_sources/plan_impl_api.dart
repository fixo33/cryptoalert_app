import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/features/plans/domain/model/plan.dart';
import 'package:tradevigil/features/plans/data/data_sources/abstract_plan_api.dart';
import 'package:dio/dio.dart';

class PlanImplApi implements AbstractPlanApi {
  final DioClient _dioClient;

  PlanImplApi(this._dioClient);

  @override
  Future<List<Plan>> getAllPlans() async {
    try {
      final response = await _dioClient.dio.get('/plans');
      return (response.data as List)
          .map((plan) => Plan.fromJson(plan))
          .toList();
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }

  @override
  Future<Plan> getPlanById(String id) async {
    try {
      final response = await _dioClient.dio.get('/plans/$id');
      return Plan.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }
}
