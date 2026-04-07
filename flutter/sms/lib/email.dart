/*

dependencies:
  flutter:
    sdk: flutter
  url_launcher: ^6.2.5

*/

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const EmailPage(),
    );
  }
}

class EmailPage extends StatelessWidget {
  const EmailPage({super.key});

  Future<void> sendEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'test@example.com',
      queryParameters: {
        'subject': 'Hello from Flutter',
        'body': 'This email was sent using Flutter!',
      },
    );

    if (!await launchUrl(emailUri)) {
      throw 'Could not launch email';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Email'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: sendEmail,
          child: const Text('SEND EMAIL'),
        ),
      ),
    );
  }
} 