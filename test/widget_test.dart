import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suraksha_mind/main.dart';

void main() {
  testWidgets('app completes onboarding and opens chat', (tester) async {
    await tester.pumpWidget(const SurakshaMindApp());

    expect(find.text('Suraksha Mind'), findsOneWidget);
    expect(find.textContaining('Choose your language'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language-english')));
    await tester.pumpAndSettle();

    expect(find.text('A calm space for difficult days'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('How are you feeling today?'), findsOneWidget);

    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.textContaining('Share what is on your mind'), findsOneWidget);
  });
}
