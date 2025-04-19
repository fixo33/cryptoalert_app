import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/features/subscriptions/domain/model/current_subscription_dto.dart';
import 'package:tradevigil/features/subscriptions/domain/model/subscription.dart';
import 'package:tradevigil/features/subscriptions/domain/model/alert_limit_status_dto.dart';
import 'abstract_subscription_api.dart';
import 'package:dio/dio.dart';

class SubscriptionImplApi implements AbstractSubscriptionApi {
  final DioClient _dioClient;
  SubscriptionImplApi(this._dioClient);

  @override
  Future<Subscription> createSubscription(Map<String, dynamic> dto) async {
    try {
      final response = await _dioClient.dio.post('/subscriptions', data: dto);
      return Subscription.fromJson(response.data);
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
  Future<Subscription> renewSubscription(String userId) async {
    try {
      final response =
          await _dioClient.dio.post('/subscriptions/$userId/renew');
      return Subscription.fromJson(response.data);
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
  Future<Subscription> changePlan(String? userId, String newPlanId,
      String pricingId, String paymentMethod, String purchaseToken) async {
    try {
      final response = await _dioClient.dio.post(
        '/subscriptions/change-plan',
        data: {
          'newPlanId': newPlanId,
          'pricingId': pricingId,
          'paymentMethod': paymentMethod,
          'userId': userId,
          'purchaseToken': purchaseToken,
        },
      );
      return Subscription.fromJson(response.data);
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
  Future<CurrentSubscriptionDto> getCurrentSubscription() async {
    try {
      final response = await _dioClient.dio.get('/subscriptions/current');
      return CurrentSubscriptionDto.fromJson(response.data);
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
  Future<AlertLimitStatusDto> getAlertLimitStatus() async {
    try {
      final response =
          await _dioClient.dio.get('/subscriptions/alert-limit-status');
      return AlertLimitStatusDto.fromJson(response.data);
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
