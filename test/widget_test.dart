import 'package:anime_generation/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('requires backend config before showing the app', (tester) async {
    await tester.pumpWidget(const AnimeGenerationApp());

    expect(find.text('Configuração necessária'), findsOneWidget);
    expect(find.textContaining('SUPABASE_URL'), findsOneWidget);
  });
}
