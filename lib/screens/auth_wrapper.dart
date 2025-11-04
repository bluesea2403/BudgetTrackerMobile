// lib/screens/auth_wrapper.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'main_screen.dart';
import 'auth_screen.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
// Gác cổng đăng nhập
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // Lắng nghe trạng thái đăng nhập 'live' từ Firebase
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Đang chờ kết nối
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // Nếu có dữ liệu (snapshot.hasData), nghĩa là user đã đăng nhập
        if (snapshot.hasData) {
return Provider<FirestoreService>(
            create: (_) => FirestoreService(),
            child: const MainScreen(),
          );
          }

        // Nếu không, user chưa đăng nhập
        return const AuthScreen(); // Đi đến màn hình đăng nhập
      },
    );
  }
}