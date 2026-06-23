import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(AppLocalizations.of(context)!.placeholderContent(label)),
    );
  }
}
