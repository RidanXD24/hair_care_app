import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hair_care_app/firebase_options.dart';
import 'package:hair_care_app/services/notification_service.dart';
import 'package:hair_care_app/views/home_screen.dart';
import 'package:hair_care_app/views/auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService.instance.init();
  runApp(const AuraHairApp());
}

class AuraHairApp extends StatelessWidget {
  const AuraHairApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AuraHair',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF8BBD0), surface: const Color(0xFFFFFDFE)),
        useMaterial3: true,
      ),
      home: const AuthEntry(),
    );
  }
}

class AuthEntry extends StatelessWidget {
  const AuthEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.pink)));
        }
        if (snapshot.data == null) {
          return const LoginScreen();
        }
        return const AuraHomePage();
      },
    );
  }
}