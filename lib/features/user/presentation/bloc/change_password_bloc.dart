import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tradevigil/features/user/domain/usecases/change_password_usecase.dart';
import 'package:tradevigil/features/user/domain/models/change_password_dto.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';

part '../events/change_password_event.dart';
part '../states/change_password_state.dart';

class ChangePasswordBloc
    extends Bloc<ChangePasswordEvent, ChangePasswordState> {
  final ChangePasswordUseCase changePasswordUseCase;

  ChangePasswordBloc({required this.changePasswordUseCase})
      : super(ChangePasswordInitial()) {
    on<ChangePasswordSubmitted>((event, emit) async {
      emit(ChangePasswordLoading());
      final Either<Failure, void> result = await changePasswordUseCase(
        ChangePasswordDto(newPassword: event.newPassword),
      );
      result.fold(
        (failure) => emit(ChangePasswordFailure(message: failure.firstMessage)),
        (_) => emit(ChangePasswordSuccess()),
      );
    });
  }
}
