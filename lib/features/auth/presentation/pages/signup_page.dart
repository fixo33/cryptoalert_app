import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/signup_bloc.dart';
import 'package:crypto_alert/core/di/injector.dart'; // para usar sl()
import 'package:crypto_alert/features/terms/presentation/pages/terms_page.dart';
import 'package:crypto_alert/features/auth/presentation/pages/login_page.dart';
import 'package:crypto_alert/core/utils/snackbar_helper.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _termsAccepted = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SignupBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sign Up'),
        ),
        body: BlocListener<SignupBloc, SignupState>(
          listener: (context, state) {
            if (state is SignupFailure) {
              SnackbarHelper.showErrorSnackbar(context, state.message);
            } else if (state is SignupSuccess) {
              // Acción al registrarse exitosamente
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                  ),
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 16.0),
                Row(
                  children: <Widget>[
                    Checkbox(
                      value: _termsAccepted,
                      onChanged: (bool? value) {
                        setState(() {
                          _termsAccepted = value ?? false;
                        });
                      },
                    ),
                    const Text('I have read the '),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const TermsPage()),
                        );
                      },
                      child: const Text(
                        'Terms & Conditions',
                        style: TextStyle(decoration: TextDecoration.underline),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
                BlocBuilder<SignupBloc, SignupState>(
                  builder: (context, state) {
                    return ElevatedButton(
                      onPressed: (_termsAccepted && state is! SignupLoading)
                          ? () {
                              context.read<SignupBloc>().add(
                                    SignupSubmitted(
                                      email: _emailController.text,
                                      password: _passwordController.text,
                                      acceptedTerms: _termsAccepted,
                                    ),
                                  );
                            }
                          : null,
                      child: state is SignupLoading
                          ? const CircularProgressIndicator()
                          : const Text('Sign Up'),
                    );
                  },
                ),
                const SizedBox(height: 16.0),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginPage()),
                      );
                    },
                    child: const Text('Already a member? Log in'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
