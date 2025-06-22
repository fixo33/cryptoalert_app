import 'dart:ui'; // Para el efecto de desenfoque
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/login_bloc.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/signup_bloc.dart';
import 'package:tradevigil/core/di/injector.dart'; // para usar sl()
import 'package:tradevigil/features/menu/presentation/pages/terms_of_service_page.dart';
import 'package:tradevigil/features/auth/presentation/pages/login_page.dart';
import 'package:tradevigil/core/routes/app_routes.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';
import 'package:tradevigil/core/utils/snackbar_helper.dart';
import 'package:tradevigil/shared/presentation/widgets/public_scaffold.dart';
import 'package:tradevigil/shared/presentation/widgets/social_login_section.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _termsAccepted = false;
  // Si lo deseas, podrías agregar un controlador para ver/ocultar la contraseña
  bool _passwordVisible = false;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        NavigatorService.pushNamedAndRemoveUntil(Routes.landing);
        return false;
      },
      child: BlocProvider(
        create: (_) => sl<SignupBloc>(),
        child: PublicScaffold(
          body: Container(
            decoration: const BoxDecoration(
              // Gradiente futurista
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0F0C29),
                  Color(0xFF302B63),
                  Color(0xFF24243E),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: MultiBlocListener(
              listeners: [
                BlocListener<SignupBloc, SignupState>(
                  listener: (context, state) {
                    if (state is SignupFailure) {
                      SnackbarHelper.showErrorSnackbar(state.message);
                    } else if (state is SignupSuccess) {
                      SnackbarHelper.showSuccessSnackbar(
                          "Registration successful! Please log in.");
                      // Acción al registrarse exitosamente
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginPage()),
                      );
                    }
                  },
                ),
                BlocListener<LoginBloc, LoginState>(
                  listener: (context, state) {
                    if (state is LoginFailure) {
                      SnackbarHelper.showErrorSnackbar(state.message);
                    } else if (state is LoginSuccess) {
                      // Cuando el login con Google es exitoso, actualizamos el estado general de Auth
                      // y navegamos a la pantalla principal.
                      context
                          .read<AuthBloc>()
                          .add(AuthLoggedIn(authResponse: state.authResponse));
                      NavigatorService.pushNamedAndRemoveUntil(Routes.main);
                    }
                  },
                ),
              ],
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    // Se envuelve en un ClipRRect con BackdropFilter para lograr el efecto "Glassmorphism"
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                            ),
                          ),
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              // Título de la pantalla
                              Text(
                                'Sign Up',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24.0),

                              // Campo de Email
                              TextFormField(
                                controller: _emailController,
                                cursorColor: Colors.cyanAccent,
                                decoration: InputDecoration(
                                  labelText: 'Email',
                                  labelStyle:
                                      const TextStyle(color: Colors.white70),
                                  prefixIcon: const Icon(
                                    Icons.email,
                                    color: Colors.white70,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: Colors.cyanAccent.withOpacity(0.5),
                                      width: 1.2,
                                    ),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                      color: Colors.cyanAccent,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                ),
                                style: const TextStyle(color: Colors.white),
                              ),
                              const SizedBox(height: 16.0),

                              // Campo de Contraseña
                              TextFormField(
                                controller: _passwordController,
                                cursorColor: Colors.cyanAccent,
                                obscureText: !_passwordVisible,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  labelStyle:
                                      const TextStyle(color: Colors.white70),
                                  prefixIcon: const Icon(
                                    Icons.lock,
                                    color: Colors.white70,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _passwordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: Colors.white30,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _passwordVisible = !_passwordVisible;
                                      });
                                    },
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: Colors.cyanAccent.withOpacity(0.5),
                                      width: 1.2,
                                    ),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                      color: Colors.cyanAccent,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                ),
                                style: const TextStyle(color: Colors.white),
                              ),
                              const SizedBox(height: 16.0),

                              // Fila para Términos y Condiciones
                              Row(
                                children: <Widget>[
                                  Checkbox(
                                    value: _termsAccepted,
                                    activeColor: Colors.cyanAccent,
                                    checkColor: Colors.black,
                                    onChanged: (bool? value) {
                                      setState(() {
                                        _termsAccepted = value ?? false;
                                      });
                                    },
                                  ),
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Text(
                                          'I have read the ',
                                          style:
                                              TextStyle(color: Colors.white70),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const TermsOfServicePage(),
                                              ),
                                            );
                                          },
                                          child: const Text(
                                            'Terms & Conditions',
                                            style: TextStyle(
                                              decoration:
                                                  TextDecoration.underline,
                                              color: Colors.cyanAccent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16.0),

                              // Botón para registrarse
                              BlocBuilder<SignupBloc, SignupState>(
                                builder: (context, state) {
                                  return ElevatedButton(
                                    onPressed: (_termsAccepted &&
                                            state is! SignupLoading)
                                        ? () {
                                            context.read<SignupBloc>().add(
                                                  SignupSubmitted(
                                                    email:
                                                        _emailController.text,
                                                    password:
                                                        _passwordController
                                                            .text,
                                                    acceptedTerms:
                                                        _termsAccepted,
                                                  ),
                                                );
                                          }
                                        : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          Colors.cyanAccent.withOpacity(0.2),
                                      foregroundColor: Colors.white,
                                      disabledForegroundColor: Colors
                                          .white54, // añadido para texto en gris cuando deshabilitado
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16.0,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                      ),
                                      side: BorderSide(
                                        color:
                                            Colors.cyanAccent.withOpacity(0.7),
                                        width: 1.2,
                                      ),
                                      elevation: 5,
                                    ),
                                    child: state is SignupLoading
                                        ? const CircularProgressIndicator(
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    Colors.white),
                                          )
                                        : const Text(
                                            'Sign Up',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                  );
                                },
                              ),
                              const SizedBox(height: 30),
                              SocialLoginSection(
                                dividerText: 'Or sign up with',
                                buttonText: 'Sign up with Google',
                                onGoogleSignInPressed: () =>
                                    _onGoogleSignInPressed(context),
                              ),
                              const SizedBox(height: 16.0),

                              // Botón para redirigir a la pantalla de login
                              Center(
                                child: TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              const LoginPage()),
                                    );
                                  },
                                  child: const Text(
                                    'Already a member? Sign in',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onGoogleSignInPressed(BuildContext context) async {
    try {
      final googleSignIn = GoogleSignIn();
      final googleUser = await googleSignIn.signIn();
      debugPrint('Google User: $googleUser');
      if (googleUser != null) {
        final googleAuth = await googleUser.authentication;
        debugPrint('Google Auth ID Token: ${googleAuth.idToken}');
        if (googleAuth.idToken != null) {
          context
              .read<LoginBloc>()
              .add(GoogleLoginSubmitted(idToken: googleAuth.idToken!));
        }
      }
    } catch (error, stacktrace) {
      debugPrint('Google Sign-Up Error: $error');
      debugPrint('Google Sign-Up Stacktrace: $stacktrace');
      SnackbarHelper.showErrorSnackbar(
          'An error occurred during Google sign-up.');
    }
  }
}
