import 'package:flutter/material.dart';

void main() => runApp(const OpenWellBeingApp());

class OpenWellBeingApp extends StatelessWidget {
  const OpenWellBeingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Open Well-Being',
      home: Scaffold(body: Center(child: Text('Open Well-Being'))),
    );
  }
}
