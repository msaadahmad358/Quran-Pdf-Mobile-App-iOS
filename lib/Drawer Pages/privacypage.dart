import 'package:flutter/material.dart';

class Privacypage extends StatelessWidget {
  const Privacypage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios),
        ),
        title: Text('Privacy Policy'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              "1. No Personal Data Collection",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'arial',
              ),
            ),
            SizedBox(height: 6),
            Text(
              "We do not collect, store, or share any personal information from users.",
              style: TextStyle(fontFamily: 'arial'),
            ),
            SizedBox(height: 16),

            Text(
              "2. Local Usage Only",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'arial',
              ),
            ),
            SizedBox(height: 6),
            Text(
              "All app features work locally on your device. No data is sent to external servers.",
              style: TextStyle(fontFamily: 'arial'),
            ),
            SizedBox(height: 16),

            Text(
              "3. Security & Transparency",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'arial',
              ),
            ),
            SizedBox(height: 6),
            Text(
              "We respect user privacy and ensure a safe and secure experience.",
              style: TextStyle(fontFamily: 'arial'),
            ),
          ],
        ),
      ),
    );
  }
}
