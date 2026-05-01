import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hager/core/router/app_router.dart';
import 'package:hager/firebase_options.dart';
import 'package:hager/screens/auth/auth_gate.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812), // Adjust this to match your design reference
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'QR Ticket',
          debugShowCheckedModeBanner: false,
          home: AuthGate(), // 👈 بس كده
          routes: AppRoutes.routes,
          onGenerateRoute: AppRoutes.onGenerateRoute,);
            },);}}