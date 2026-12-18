import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/app_store.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    required this.client,
    required this.appBuilder,
    super.key,
  });

  final SupabaseClient client;
  final Widget Function(AppStore store) appBuilder;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late User? _user;
  StreamSubscription<AuthState>? _authSubscription;
  AppStore? _store;

  @override
  void initState() {
    super.initState();
    _user = widget.client.auth.currentUser;
    _setStoreForUser(_user);
    _authSubscription = widget.client.auth.onAuthStateChange.listen((state) {
      if (!mounted) return;
      final nextUser = state.session?.user;
      if (nextUser?.id != _user?.id) {
        setState(() {
          _user = nextUser;
          _setStoreForUser(nextUser);
        });
      }
    });
  }

  void _setStoreForUser(User? user) {
    _store?.dispose();
    _store = user == null ? null : AppStore(client: widget.client, user: user);
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _store?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user == null) return AuthScreen(client: widget.client);
    return KeyedSubtree(
      key: ValueKey(user.id),
      child: widget.appBuilder(_store!),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({required this.client, super.key});

  final SupabaseClient client;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _isRegistering = false;
  bool _isBusy = false;
  bool _obscurePassword = true;
  String? _message;
  bool _isError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    color: Color(0xFF60A5FA),
                    size: 52,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Anime Generation',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isRegistering
                        ? 'Crie sua conta e leve sua lista com você.'
                        : 'Entre para acessar seus animes e mangás.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 28),
                  if (_isRegistering) ...[
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.nickname],
                      decoration: const InputDecoration(
                        labelText: 'Nome de exibição',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        final name = value?.trim() ?? '';
                        if (name.length < 2) {
                          return 'Informe pelo menos 2 caracteres.';
                        }
                        if (name.length > 40) {
                          return 'O nome deve ter até 40 caracteres.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'E-mail',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(email)) {
                        return 'Informe um e-mail válido.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    autofillHints: [
                      _isRegistering
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    decoration: InputDecoration(
                      labelText: 'Senha',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip:
                            _obscurePassword ? 'Mostrar senha' : 'Ocultar senha',
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if ((value ?? '').length < 8) {
                        return 'A senha deve ter pelo menos 8 caracteres.';
                      }
                      return null;
                    },
                  ),
                  if (_isRegistering) ...[
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _confirmationController,
                      obscureText: _obscurePassword,
                      decoration: const InputDecoration(
                        labelText: 'Confirme a senha',
                        prefixIcon: Icon(Icons.lock_reset_outlined),
                      ),
                      validator: (value) {
                        if (value != _passwordController.text) {
                          return 'As senhas não correspondem.';
                        }
                        return null;
                      },
                    ),
                  ],
                  if (_message != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _message!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _isError
                            ? Theme.of(context).colorScheme.error
                            : const Color(0xFF93C5FD),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _isBusy ? null : _submit,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: _isBusy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_isRegistering ? 'Criar conta' : 'Entrar'),
                    ),
                  ),
                  if (!_isRegistering)
                    Align(
                      alignment: Alignment.center,
                      child: TextButton(
                        onPressed: _isBusy ? null : _sendPasswordReset,
                        child: const Text('Esqueci minha senha'),
                      ),
                    ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _isBusy
                        ? null
                        : () => setState(() {
                              _isRegistering = !_isRegistering;
                              _message = null;
                              _isError = false;
                              _formKey.currentState?.reset();
                            }),
                    child: Text(
                      _isRegistering
                          ? 'Já tem uma conta? Entrar'
                          : 'Ainda não tem uma conta? Cadastre-se',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sua senha é processada pelo Supabase Auth e não é armazenada pelo aplicativo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isBusy = true;
      _message = null;
    });
    try {
      if (_isRegistering) {
        final response = await widget.client.auth.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          data: {'display_name': _nameController.text.trim()},
        );
        if (response.session == null && mounted) {
          setState(() {
            _isError = false;
            _message =
                'Conta criada. Confirme seu e-mail antes de fazer login.';
          });
        }
      } else {
        await widget.client.auth.signInWithPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }
    } on AuthException catch (error) {
      if (mounted) _showError(error.message);
    } on Exception catch (error) {
      if (mounted) _showError('Não foi possível concluir a operação: $error');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _sendPasswordReset() async {
    final email = _emailController.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() {
        _isError = true;
        _message = 'Informe seu e-mail para receber o link de recuperação.';
      });
      return;
    }
    setState(() {
      _isBusy = true;
      _message = null;
    });
    try {
      await widget.client.auth.resetPasswordForEmail(email);
      if (mounted) {
        setState(() {
          _isError = false;
          _message = 'Se o e-mail estiver cadastrado, enviaremos um link.';
        });
      }
    } on AuthException catch (error) {
      if (mounted) _showError(error.message);
    } on Exception catch (error) {
      if (mounted) _showError('Não foi possível enviar o link: $error');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showError(String message) {
    setState(() {
      _isError = true;
      _message = message;
    });
  }
}

class BackendSetupScreen extends StatelessWidget {
  const BackendSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: const Padding(
            padding: EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off_outlined,
                    color: Color(0xFF60A5FA), size: 48),
                SizedBox(height: 16),
                Text(
                  'Configuração necessária',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),
                Text(
                  'Para criar conta e sincronizar seus dados, configure SUPABASE_URL e SUPABASE_ANON_KEY ao compilar. Consulte docs/SUPABASE.md.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
