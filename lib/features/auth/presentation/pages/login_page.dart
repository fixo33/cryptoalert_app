import 'package:crypto_alert/core/routes/app_routes.dart';
import 'package:crypto_alert/core/utils/navigator_service.dart';
import 'package:crypto_alert/core/utils/snackbar_helper.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/login_bloc.dart';
import 'package:crypto_alert/features/auth/presentation/pages/signup_page.dart';
import 'package:flutter/material.dart';
import 'package:crypto_alert/features/reset_password/presentation/pages/reset_password_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _keepMeLoggedIn = false;

  @override
  void initState() {
    super.initState();
    // Verificar si el usuario ya está autenticado al iniciar la página
    _checkAuthentication();
  }

  void _checkAuthentication() {
    final authBloc = BlocProvider.of<AuthBloc>(context);
    if (authBloc.state is Authenticated) {
      // Si está autenticado, redirigir a la página principal
      NavigatorService.pushReplacementNamed(Routes.main);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          // No es necesario el ModalRoute check aquí, ya que _checkAuthentication se encarga de la redirección inicial
          Future.microtask(() {
            NavigatorService.pushNamedAndRemoveUntil(Routes.main);
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Login'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              NavigatorService.pushNamedAndRemoveUntil(Routes.main);
            },
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: BlocListener<LoginBloc, LoginState>(
            listener: (context, state) {
              if (state is LoginFailure) {
                SnackbarHelper.showErrorSnackbar(context, state.message);
              } else if (state is LoginSuccess) {
                SnackbarHelper.showSuccessSnackbar(
                  context,
                  'Login successful!',
                );
              }
            },
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Cambiado de CustomTextField a TextFormField para el email
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16.0),
                  // Cambiado de CustomTextField a TextFormField para la contraseña
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(labelText: 'Password'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16.0),
                  Row(
                    children: <Widget>[
                      Checkbox(
                        value: _keepMeLoggedIn,
                        onChanged: (bool? value) {
                          setState(() {
                            _keepMeLoggedIn = value ?? false;
                          });
                        },
                      ),
                      const Text('Keep me logged in'),
                    ],
                  ),
                  const SizedBox(height: 16.0),
                  BlocBuilder<LoginBloc, LoginState>(builder: (context, state) {
                    return ElevatedButton(
                      onPressed:
                          state is! LoginLoading ? _onLoginButtonPressed : null,
                      child: state is LoginLoading
                          ? const CircularProgressIndicator()
                          : const Text('Login'),
                    );
                  }),
                  const SizedBox(height: 16.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const ResetPasswordPage()),
                          );
                        },
                        child: const Text('Forgot Password'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const SignUpPage()),
                          );
                        },
                        child: const Text('Sign Up'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onLoginButtonPressed() {
    if (_formKey.currentState!.validate()) {
      context.read<LoginBloc>().add(
            LoginSubmitted(
              email: _emailController.text,
              password: _passwordController.text,
            ),
          );
    }
  }
}
