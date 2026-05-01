import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:hager/screens/staff/staff_home_screen.dart';


// غير دول حسب شاشاتك عندك
import '../admin/admin_home_screen.dart';
import '../main/home_screen.dart';
import 'login_screen.dart';


class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(), // 👈 المهم
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        // ❌ مش مسجل
        if (user == null) {
          return LoginScreen();
        }

        // ✅ مسجل → نجيب role
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final doc = snap.data;

            if (doc == null || !doc.exists) {
              /// 👈 اعمل create لليوزر تلقائي
              FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .set({
                'email': user.email,
                'name': user.displayName ?? '',
                'createdAt': FieldValue.serverTimestamp(),
              });

              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final raw = doc.data();

            if (raw == null) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final data = raw as Map<String, dynamic>;

            final role = data['role'] ?? 'user';

            // 🎯 التوجيه حسب النوع
            if (role == 'admin') {
              return const AdminHomeScreen();
            } else if (role == 'employee') {
              return const StaffHomeScreen();
            } else {
              return const HomeScreen();
            }
          },
        );
      },
    );
  }
}