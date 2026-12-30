import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import "colors.dart";
import "timer_page.dart";

const useEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');
const demoProject = 'demo-kr1-abdukazhirov';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DatabaseReference? messages;
  try {
    if (useEmulator) {
      final app = await Firebase.initializeApp(demoProjectId: demoProject);
      final database = FirebaseDatabase.instanceFor(
        app: app,
        databaseURL: 'https://$demoProject-default-rtdb.firebaseio.com',
      );
      database.useDatabaseEmulator('127.0.0.1', 9000);
      messages = database.ref('messages');
    } else {
      final FirebaseOptions? options = DefaultFirebaseOptions.currentPlatform;
      if (options != null) {
        await Firebase.initializeApp(options: options);
        messages = FirebaseDatabase.instance.ref('messages');
      }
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
  Widget build(BuildContext context) => MaterialApp(
    title: "Пульс",
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: orange),
      scaffoldBackgroundColor: paper,
    ),
    home: TimerPage(messages: messages),
  );
}
