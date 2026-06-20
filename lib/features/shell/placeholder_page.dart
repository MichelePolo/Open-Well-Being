import 'package:flutter/material.dart';

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Contenuto: $label'));
  }
}
