import 'package:babyshophub/pages/Admin/HomeAdmin.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:babyshophub/pages/WelcomePage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: 'AIzaSyDI21zC0yTLtNBPn0PvEOmu61q8fw4xp60',
      appId: '1:71265009194:android:964251299cdac7dbdfcd53',
      messagingSenderId: '71265009194',
      projectId: 'babyshophub69',
      storageBucket: 'babyshophub69.appspot.com',
    ),
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BabyShopHub',
      debugShowCheckedModeBanner: false,
      home: WelcomePage(),
    );
  }
}
