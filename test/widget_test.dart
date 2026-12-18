import 'package:anime_generation/auth_gate.dart';
import 'package:anime_generation/main.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  testWidgets('requires backend config before showing the app', (tester) async {
    await tester.pumpWidget(const AnimeGenerationApp());

    expect(find.text('Configuração necessária'), findsOneWidget);
    expect(find.textContaining('SUPABASE_URL'), findsOneWidget);
  });

  testWidgets('shows sign in and registration forms', (tester) async {
    final client = SupabaseClient(
      'https://anime-generation.supabase.co',
      'test-public-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    await tester.pumpWidget(MaterialApp(home: AuthScreen(client: client)));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Esqueci minha senha'), findsOneWidget);
    await tester.tap(find.text('Ainda não tem uma conta? Cadastre-se'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Criar conta'), findsOneWidget);
    expect(find.text('Nome de exibição'), findsOneWidget);
    expect(find.text('Confirme a senha'), findsOneWidget);
    await tester.tap(find.text('Criar conta'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Informe pelo menos 2 caracteres.'), findsOneWidget);
    expect(find.text('Informe um e-mail válido.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await client.dispose();
  });
}
