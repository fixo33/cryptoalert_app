import 'package:tradevigil/features/subscriptions/domain/model/current_subscription_dto.dart';
import 'package:tradevigil/features/subscriptions/domain/model/subscription.dart';
import 'package:tradevigil/features/subscriptions/domain/repositories/subscription_repository.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:dio/dio.dart';
import 'package:dartz/dartz.dart';
import '../data_sources/abstract_subscription_api.dart';
import 'package:tradevigil/features/subscriptions/domain/model/alert_limit_status_dto.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final AbstractSubscriptionApi _subscriptionApi;
  SubscriptionRepositoryImpl(this._subscriptionApi);

  @override
  Future<Either<Failure, Subscription>> createSubscription(
      Map<String, dynamic> dto) async {
    try {
      final result = await _subscriptionApi.createSubscription(dto);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on DioException catch (e) {
      return Left(
          ServerFailure(e.response?.data['message'], e.response?.statusCode));
    }
  }

  @override
  Future<Either<Failure, Subscription>> renewSubscription(String userId) async {
    try {
      final result = await _subscriptionApi.renewSubscription(userId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on DioException catch (e) {
      return Left(
          ServerFailure(e.response?.data['message'], e.response?.statusCode));
    }
  }

  @override
  Future<Either<Failure, Subscription>> changePlan(
      String? userId,
      String newPlanId,
      String pricingId,
      String paymentMethod,
      String purchaseToken) async {
    try {
      final result = await _subscriptionApi.changePlan(
          userId, newPlanId, pricingId, paymentMethod, purchaseToken);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on DioException catch (e) {
      return Left(
          ServerFailure(e.response?.data['message'], e.response?.statusCode));
    }
  }

  @override
  Future<Either<Failure, CurrentSubscriptionDto>>
      getCurrentSubscription() async {
    try {
      final result = await _subscriptionApi.getCurrentSubscription();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on DioException catch (e) {
      return Left(
          ServerFailure(e.response?.data['message'], e.response?.statusCode));
    }
  }

  @override
  Future<Either<Failure, AlertLimitStatusDto>> getAlertLimitStatus() async {
    try {
      final result = await _subscriptionApi.getAlertLimitStatus();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on DioException catch (e) {
      return Left(
          ServerFailure(e.response?.data['message'], e.response?.statusCode));
    }
  }
}
