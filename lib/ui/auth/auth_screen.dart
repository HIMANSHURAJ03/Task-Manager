import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/auth_bloc.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> form = GlobalKey<FormState>();

  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();

  bool register = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }


  void _submit() {
    if (!(form.currentState?.validate() ?? false)) {
      return;
    }

    final emailValue = email.text.trim();
    final passwordValue = password.text;

    final authBloc = context.read<AuthBloc>();

    if (register) {
      authBloc.add(
        AuthRegisterRequested(
          email: emailValue,
          password: passwordValue,
        ),
      );
    } else {
      authBloc.add(
        AuthSignInRequested(
          email: emailValue,
          password: passwordValue,
        ),
      );
    }
  }



  void _toggleMode() {
    setState(() {
      register = !register;
    });

    // Clear previous validation errors.
    form.currentState?.reset();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 420,
              ),
              child: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  return Form(
                    key: form,
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                      children: [


                        Icon(
                          Icons.checklist_rounded,
                          size: 72,
                          color: Theme.of(context)
                              .colorScheme
                              .primary,
                        ),

                        const SizedBox(height: 16),


                        Text(
                          register
                              ? 'Create account'
                              : 'Welcome back',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),


                        Text(
                          register
                              ? 'Start organizing your tasks.'
                              : 'Sign in to sync your tasks securely.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium,
                        ),

                        const SizedBox(height: 28),

                        TextFormField(
                          controller: email,
                          enabled: !state.loading,
                          keyboardType:
                          TextInputType.emailAddress,
                          textInputAction:
                          TextInputAction.next,
                          autofillHints: const [
                            AutofillHints.email,
                          ],
                          decoration:
                          const InputDecoration(
                            labelText: 'Email',
                            hintText: 'Enter your email',
                            prefixIcon:
                            Icon(Icons.email_outlined),
                          ),
                          validator: (value) {
                            final emailValue =
                                value?.trim() ?? '';

                            if (emailValue.isEmpty) {
                              return 'Email is required';
                            }

                            if (!emailValue.contains('@') ||
                                !emailValue.contains('.')) {
                              return 'Enter a valid email';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: password,
                          enabled: !state.loading,
                          obscureText:
                          obscurePassword,
                          textInputAction:
                          TextInputAction.done,
                          autofillHints: const [
                            AutofillHints.password,
                          ],
                          onFieldSubmitted: (_) {
                            if (!state.loading) {
                              _submit();
                            }
                          },
                          decoration:
                          InputDecoration(
                            labelText: 'Password',
                            hintText:
                            'Enter your password',
                            prefixIcon:
                            const Icon(
                              Icons.lock_outline,
                            ),
                            suffixIcon:
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  obscurePassword =
                                  !obscurePassword;
                                });
                              },
                              icon: Icon(
                                obscurePassword
                                    ? Icons
                                    .visibility_outlined
                                    : Icons
                                    .visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: (value) {
                            final passwordValue =
                                value ?? '';

                            if (passwordValue.isEmpty) {
                              return 'Password is required';
                            }

                            if (passwordValue.length < 6) {
                              return 'Use at least 6 characters';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        // =====================================================
                        // ERROR MESSAGE
                        // =====================================================

                        if (state.error != null &&
                            state.error!.trim().isNotEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding:
                            const EdgeInsets.all(12),
                            margin:
                            const EdgeInsets.only(
                              bottom: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .errorContainer,
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                            child: Row(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons
                                      .error_outline,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onErrorContainer,
                                ),
                                const SizedBox(
                                  width: 8,
                                ),
                                Expanded(
                                  child: Text(
                                    state.error!,
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      )
                                          .colorScheme
                                          .onErrorContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        // =====================================================
                        // LOGIN / REGISTER BUTTON
                        // =====================================================

                        SizedBox(
                          height: 50,
                          child: FilledButton(
                            onPressed:
                            state.loading
                                ? null
                                : _submit,
                            child: state.loading
                                ? const SizedBox(
                              width: 22,
                              height: 22,
                              child:
                              CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                                : Text(
                              register
                                  ? 'Create account'
                                  : 'Sign in',
                              style:
                              const TextStyle(
                                fontSize: 16,
                                fontWeight:
                                FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        // =====================================================
                        // SWITCH LOGIN / REGISTER
                        // =====================================================

                        TextButton(
                          onPressed: state.loading
                              ? null
                              : _toggleMode,
                          child: Text(
                            register
                                ? 'Already have an account? Sign in'
                                : 'New here? Create an account',
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}