import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// Pagina educativa sull'origine del nome "Eliza": il chatbot di Weizenbaum,
/// Eliza Doolittle del "Pigmalione" di Shaw e il mito di Ovidio.
class WhyElizaPage extends StatelessWidget {
  const WhyElizaPage({super.key});

  // Fonti Wikipedia, localizzate per lingua dell'app.
  static const _urls = {
    'it': [
      'https://it.wikipedia.org/wiki/ELIZA_(chat_bot)',
      'https://it.wikipedia.org/wiki/Pigmalione_(Shaw)',
      'https://it.wikipedia.org/wiki/Pigmalione',
    ],
    'en': [
      'https://en.wikipedia.org/wiki/ELIZA',
      'https://en.wikipedia.org/wiki/Pygmalion_(play)',
      'https://en.wikipedia.org/wiki/Pygmalion_(mythology)',
    ],
  };

  Future<void> _open(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      // best-effort: se non si può aprire il browser, non facciamo nulla.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    final urls = _urls[Localizations.localeOf(context).languageCode] ?? _urls['en']!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsWhyEliza)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.whyElizaIntro,
              style: t.titleMedium?.copyWith(fontStyle: FontStyle.italic)),
          const SizedBox(height: 8),
          _Section(
            title: l10n.whyElizaChatbotTitle,
            body: l10n.whyElizaChatbotBody,
            linkLabel: l10n.whyElizaOpenWikipedia,
            onOpen: () => _open(urls[0]),
          ),
          _Section(
            title: l10n.whyElizaShawTitle,
            body: l10n.whyElizaShawBody,
            linkLabel: l10n.whyElizaOpenWikipedia,
            onOpen: () => _open(urls[1]),
          ),
          _Section(
            title: l10n.whyElizaOvidTitle,
            body: l10n.whyElizaOvidBody,
            linkLabel: l10n.whyElizaOpenWikipedia,
            onOpen: () => _open(urls[2]),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.body,
    required this.linkLabel,
    required this.onOpen,
  });
  final String title;
  final String body;
  final String linkLabel;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(body, style: t.bodyMedium?.copyWith(color: muted, height: 1.5)),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onOpen,
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(linkLabel),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.terracotta,
                padding: EdgeInsets.zero,
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
