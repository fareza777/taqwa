import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa/app_theme.dart';
import 'package:taqwa/widgets/section_card.dart';

void main() {
  testWidgets('GoldOrnament renders diamond', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: GoldOrnament())),
    );
    expect(find.byType(GoldOrnament), findsOneWidget);
  });

  testWidgets('TagChip shows its label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TagChip(text: 'Makkiyah'))),
    );
    expect(find.text('Makkiyah'), findsOneWidget);
  });

  testWidgets('Taqwa light theme builds', (tester) async {
    expect(SirajTheme.light(appPalettes[0]), isA<ThemeData>());
    expect(SirajTheme.dark(appPalettes[0]), isA<ThemeData>());
  });
}
