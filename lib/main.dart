import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DatabaseReference? messages;
  try {
    final FirebaseOptions? options = DefaultFirebaseOptions.currentPlatform;
    if (options != null) {
      await Firebase.initializeApp(options: options);
      messages = FirebaseDatabase.instance.ref('messages');
    }
  } catch (error) {
    debugPrint('Firebase: $error');
  }
  runApp(MainApp(messages: messages));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, this.messages});
  final DatabaseReference? messages;

  @override
  Widget build(BuildContext context) => const MaterialApp(
    home: Scaffold(body: Center(child: Text('Пульс'))),
  );
}
