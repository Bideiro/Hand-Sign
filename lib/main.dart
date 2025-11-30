import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hci_proj/firebase_options.dart';
import 'package:hci_proj/pages/basura.dart';
import 'package:hci_proj/pages/homescreen.dart';
import 'package:hci_proj/pages/login_screen.dart';
import 'package:hci_proj/pages/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    //KUNG GUSTO MAG TEST NG IBANG SCREEN PALITAN LANG ANG HOMEPAGE() TAS IMPORT
    return MaterialApp(
        debugShowCheckedModeBanner: false, home: WelcomeScreen());
  }
}
