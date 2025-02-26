import 'package:bloc/bloc.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/pairs/domain/dto/pair_with_asset_image_dto.dart';
import 'package:crypto_alert/features/pairs/domain/usecases/get_pairs_with_asset_image_usecase.dart';

abstract class PairSelectOptionsState {}

class PairSelectOptionsInitial extends PairSelectOptionsState {}

class PairSelectOptionsLoading extends PairSelectOptionsState {}

class PairSelectOptionsLoaded extends PairSelectOptionsState {
  final List<PairWithAssetImageDto> pairs;
  PairSelectOptionsLoaded(this.pairs);
}

class PairSelectOptionsError extends PairSelectOptionsState {
  final String message;
  PairSelectOptionsError(this.message);
}

class PairSelectOptionsCubit extends Cubit<PairSelectOptionsState> {
  final GetPairsWithAssetImageUseCase useCase;

  PairSelectOptionsCubit({required this.useCase})
      : super(PairSelectOptionsInitial());

  Future<void> loadPairs() async {
    emit(PairSelectOptionsLoading());
    final result = await useCase(NoParams());
    result.fold(
      (failure) => emit(PairSelectOptionsError(_mapFailureToMessage(failure))),
      (pairs) => emit(PairSelectOptionsLoaded(pairs)),
    );
  }

  String _mapFailureToMessage(Failure failure) {
    return failure.errorMessage;
  }
}
