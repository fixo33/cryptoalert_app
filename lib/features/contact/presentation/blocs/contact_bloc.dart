import 'package:bloc/bloc.dart';
import 'package:crypto_alert/features/contact/domain/usecases/send_contact_email_usecase.dart';
import 'package:crypto_alert/features/contact/domain/dto/create_contact_dto.dart';
import 'package:dartz/dartz.dart';

part 'contact_event.dart';
part 'contact_state.dart';

class ContactBloc extends Bloc<ContactEvent, ContactState> {
  final SendContactEmailUseCase sendContactEmailUseCase;

  ContactBloc({required this.sendContactEmailUseCase})
      : super(ContactInitial()) {
    on<SendContactEmailEvent>((event, emit) async {
      emit(ContactLoading());
      final Either result = await sendContactEmailUseCase(
        CreateContactDto(
          name: event.name,
          email: event.email,
          subject: event.subject,
          message: event.message,
        ),
      );
      result.fold(
        (failure) => emit(ContactFailure(message: failure.toString())),
        (_) => emit(ContactSuccess()),
      );
    });
  }
}
