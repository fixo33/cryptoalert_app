import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/data/models/plan.dart';
import 'package:crypto_alert/features/plans/domain/usecases/get_plans_usecases.dart';
import 'package:crypto_alert/features/plans/presentation/bloc/plans_event.dart';
import 'package:crypto_alert/features/plans/presentation/bloc/plans_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PlansBloc extends Bloc<PlansEvent, PlansState> {
  final GetPlansUseCase getPlansUseCase;

  PlansBloc({required this.getPlansUseCase}) : super(PlansInitial()) {
    on<LoadPlans>((event, emit) async {
      emit(PlansLoading());
      final failureOrPlans = await getPlansUseCase(NoParams());
      failureOrPlans.fold(
        (failure) => emit(PlansError(failure.errorMessage)),
        (plans) => emit(PlansLoaded(plans)),
      );
    });
  }
}
