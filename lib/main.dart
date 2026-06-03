import 'package:flutter/material.dart';
import 'bai6.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bài tập 6',
      theme: ThemeData(
        primarySwatch: Colors.pink,
      ),
      home: const Bai6(),
    );
  }
}