import 'package:anime_generation/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the app shell and explains session-only data',
      (tester) async {
    await tester.pumpWidget(const AnimeGenerationApp());

    expect(find.text('Anime Generation'), findsOneWidget);
    expect(find.text('Seu espaço para animes e mangás'), findsOneWidget);
    expect(
      find.text(
        'Versão inicial: os dados ficam apenas nesta sessão e não são sincronizados.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('allows adding a title to the local anime catalog',
      (tester) async {
    await tester.pumpWidget(const AnimeGenerationApp());

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Animes'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Adicionar título'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Título de teste');
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();

    expect(find.text('Título de teste'), findsOneWidget);
  });
}
