import 'package:bloc/bloc.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:tradevigil/data/models/auth_response.dart';
import 'package:tradevigil/shared/domain/repositories/token_repository.dart';
import 'package:tradevigil/features/auth/domain/usecases/get_session_usecase.dart';

part '../events/auth_event.dart';
part '../states/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final TokenRepository tokenRepository;
  final GetSessionUseCase getSessionUseCase;

  AuthBloc({required this.tokenRepository, required this.getSessionUseCase})
      : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoggedIn>(_onAuthLoggedIn);
    on<AuthLoggedOut>(_onAuthLoggedOut);
  }

  Future<void> _emitUnauthenticated(Emitter<AuthState> emit,
      {bool clearToken = false}) async {
    if (clearToken) {
      await tokenRepository.clearToken();
    }
    emit(Unauthenticated());
  }

  Future<void> _onAuthCheckRequested(
      AuthCheckRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final token = await tokenRepository.fetchToken();
    if (token != null) {
      final result = await getSessionUseCase(NoParams());
      final isFailure = result.fold((failure) => true, (session) => false);
      if (isFailure) {
        await _emitUnauthenticated(emit, clearToken: true);
      } else {
        final session = result.fold((failure) => null, (session) => session);
        if (session == null) {
          await _emitUnauthenticated(emit, clearToken: true);
          return;
        }
        final authResponse = AuthResponse(token: token, user: session);
        emit(Authenticated(authResponse: authResponse));
      }
    } else {
      await _emitUnauthenticated(emit);
    }
  }

  void _onAuthLoggedIn(AuthLoggedIn event, Emitter<AuthState> emit) {
    emit(Authenticated(authResponse: event.authResponse));
  }

  Future<void> _onAuthLoggedOut(
      AuthLoggedOut event, Emitter<AuthState> emit) async {
    await _emitUnauthenticated(emit, clearToken: true);
  }
}
