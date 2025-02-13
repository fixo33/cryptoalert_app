import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:crypto_alert/data/models/auth_response.dart';

part '../events/auth_event.dart';
part '../states/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<AuthLoggedIn>((event, emit) {
      emit(Authenticated(authResponse: event.authResponse));
    });

    on<AuthLoggedOut>((event, emit) {
      emit(Unauthenticated());
    });
  }
}