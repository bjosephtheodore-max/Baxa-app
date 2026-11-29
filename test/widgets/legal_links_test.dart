// Mention et liens légaux (lib/widgets/legal_links.dart).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:baxa/widgets/legal_links.dart';

void main() {
  test('les liens pointent vers getbaxa.com', () {
    expect(kTermsUrl, 'https://getbaxa.com/conditions');
    expect(kPrivacyUrl, 'https://getbaxa.com/confidentialite');
  });

  testWidgets('la mention cite les deux textes', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: LegalConsentNote(action: 'En créant votre compte')),
    ));
    final text = tester.widget<Text>(find.byType(Text)).textSpan!.toPlainText();
    expect(text, contains('En créant votre compte, vous acceptez'));
    expect(text, contains("Conditions d'utilisation"));
    expect(text, contains('Politique de confidentialité'));
  });

  testWidgets('les liens du profil s\'affichent', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: LegalLinksRow()),
    ));
    expect(find.text("Conditions d'utilisation"), findsOneWidget);
    expect(find.text('Confidentialité'), findsOneWidget);
  });
}
