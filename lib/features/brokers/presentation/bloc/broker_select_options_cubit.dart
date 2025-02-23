// dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/brokers/domain/dto/broker_select_option_with_image_dto.dart';
import 'package:crypto_alert/features/brokers/domain/usecases/get_broker_select_options_usecase.dart';
import 'package:dartz/dartz.dart';

abstract class BrokerSelectOptionsState {}

class BrokerSelectOptionsInitial extends BrokerSelectOptionsState {}

class BrokerSelectOptionsLoading extends BrokerSelectOptionsState {}

class BrokerSelectOptionsLoaded extends BrokerSelectOptionsState {
  final List<BrokerSelectOptionWithImageDto> brokers;
  BrokerSelectOptionsLoaded(this.brokers);
}

class BrokerSelectOptionsError extends BrokerSelectOptionsState {
  final String message;
  BrokerSelectOptionsError(this.message);
}

class BrokerSelectOptionsCubit extends Cubit<BrokerSelectOptionsState> {
  final GetBrokerSelectOptionsUseCase getOptionsUseCase;

  BrokerSelectOptionsCubit(this.getOptionsUseCase)
      : super(BrokerSelectOptionsInitial());

  Future<void> loadBrokers() async {
    emit(BrokerSelectOptionsLoading());
    final result = await getOptionsUseCase(NoParams());
    result.fold(
      (failure) => emit(BrokerSelectOptionsError(failure.errorMessage)),
      (brokers) => emit(BrokerSelectOptionsLoaded(brokers)),
    );
  }
}