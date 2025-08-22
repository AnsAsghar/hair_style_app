import 'package:flutter/material.dart';

void main() {
  runApp(const SimpleHairStyleApp());
}

class SimpleHairStyleApp extends StatelessWidget {
  const SimpleHairStyleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hair Style App',
      theme: ThemeData.dark(),
      debugShowCheckedModeBanner: false,
      home: const CaptureScreen(),
    );
  }
}

class CaptureScreen extends StatelessWidget {
  const CaptureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hair Style App'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.content_cut, size: 100),
            SizedBox(height: 20),
            Text(
              'Hair Style App',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text('Ready to capture and style your hair!'),
          ],
        ),
      ),
    );
  }
}
