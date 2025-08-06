import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_new_app/screens/login_screen.dart';
import 'package:my_new_app/screens/home_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasData) {
          return HomeScreen(); // ถ้าล็อกอินแล้วไปหน้า RecipeScreen
        }
        return LoginScreen(); // ถ้ายังไม่ได้ล็อกอินให้ไปที่หน้า Login
      },
    );
  }
}
