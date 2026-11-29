import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// ============================================================
// LIENS LÉGAUX — conditions d'utilisation et confidentialité
// ============================================================
// La loi sénégalaise n° 2008-12 (art. 58) impose d'informer la personne
// « au plus tard lors de la collecte » : d'où la mention sous les boutons
// de départ (accueil client, inscription structure, connexion staff), et
// des liens permanents dans Mon profil / les Réglages. Le Play Store
// l'attend aussi. Les textes eux-mêmes sont sur getbaxa.com.

const String kTermsUrl = 'https://getbaxa.com/conditions';
const String kPrivacyUrl = 'https://getbaxa.com/confidentialite';

/// Ouvre une page légale dans le navigateur du téléphone.
Future<void> openLegalPage(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) throw Exception('non ouvert');
  } catch (_) {
    messenger?.showSnackBar(
      SnackBar(content: Text('Impossible d\'ouvrir $url')),
    );
  }
}

/// « En continuant, vous acceptez les Conditions d'utilisation et la
/// Politique de confidentialité. » — liens cliquables. [action] précise le
/// geste (« En continuant », « En créant votre compte »…).
class LegalConsentNote extends StatefulWidget {
  final String action;
  final TextAlign textAlign;
  const LegalConsentNote({
    super.key,
    this.action = 'En continuant',
    this.textAlign = TextAlign.center,
  });

  @override
  State<LegalConsentNote> createState() => _LegalConsentNoteState();
}

class _LegalConsentNoteState extends State<LegalConsentNote> {
  late final TapGestureRecognizer _terms;
  late final TapGestureRecognizer _privacy;

  @override
  void initState() {
    super.initState();
    _terms = TapGestureRecognizer()
      ..onTap = () => openLegalPage(context, kTermsUrl);
    _privacy = TapGestureRecognizer()
      ..onTap = () => openLegalPage(context, kPrivacyUrl);
  }

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontSize: 11.5,
      height: 1.45,
      color: Colors.grey.shade600,
    );
    final link = base.copyWith(
      color: Colors.grey.shade800,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: '${widget.action}, vous acceptez les '),
          TextSpan(
            text: 'Conditions d\'utilisation',
            style: link,
            recognizer: _terms,
          ),
          const TextSpan(text: ' et la '),
          TextSpan(
            text: 'Politique de confidentialité',
            style: link,
            recognizer: _privacy,
          ),
          const TextSpan(text: ' de Baxa.'),
        ],
      ),
      textAlign: widget.textAlign,
    );
  }
}

/// Deux liens discrets, côte à côte : à placer en bas de Mon profil /
/// des Réglages.
class LegalLinksRow extends StatelessWidget {
  const LegalLinksRow({super.key});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 12,
      color: Colors.grey.shade600,
      decoration: TextDecoration.underline,
    );
    Widget link(String label, String url) => InkWell(
      onTap: () => openLegalPage(context, url),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Text(label, style: style),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        link('Conditions d\'utilisation', kTermsUrl),
        Text('·', style: TextStyle(color: Colors.grey.shade400)),
        link('Confidentialité', kPrivacyUrl),
      ],
    );
  }
}
