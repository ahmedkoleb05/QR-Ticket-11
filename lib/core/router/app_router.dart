import 'package:flutter/material.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/main/home_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/signup_screen.dart';
import '../../screens/auth/reset_password_screen.dart';
import '../../screens/auth/verification_screen.dart';
import '../../screens/main/welcome_screen.dart';
import '../../screens/main/edit_profile_screen.dart';
import '../../screens/payment/payment_screen.dart';
import '../../screens/payment/payment_under_review_screen.dart';
import '../../screens/payment/payment_upload_flow.dart';
import '../../screens/tickets/qr_ticket_screen.dart';
import '../../screens/tickets/tickets_history_screen.dart';
import '../../screens/matches/football_detail_screen.dart';
import '../../screens/matches/football_matches_screen.dart';
import '../../screens/admin/admin_dashboard_screen.dart';
import '../../screens/admin/admin_login_screen.dart';
import '../../screens/admin/admin_tickets_screen.dart';
import '../../screens/staff/staff_home_screen.dart';
import '../../screens/staff/scanner_screen.dart';
import '../../screens/staff/success_screen.dart';
import '../../screens/staff/failure_screen.dart';

class AppRoutes {
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String footballMatches = '/matches/football';

  static const String footballMatchDetail = '/matches/football/detail';

  static const String qrTicket = '/qr_ticket';
  static const String forgotPassword = '/forgot_password';
  static const String resetPassword = '/reset_password';
  static const String editProfile = '/edit_profile';
  static const String payment = '/payment';
  static const String paymentUpload = '/payment/upload';
  static const String paymentUnderReview = '/payment/under_review';
  static const String adminLogin = '/admin/login';
  static const String adminDashboard = '/admin';
  static const String adminTickets = '/admin/tickets';
  static const String ticketsHistory = '/tickets/history';
  static const String verification = '/verification';

  static const String staffScanTicket = '/staff/scan_ticket';
  static const String staffScanner = '/staff/scanner';
  static const String staffSuccess = '/staff/success';
  static const String staffFailure = '/staff/failure';

  static Map<String, WidgetBuilder> get routes {
    return {
      welcome: (context) => const WelcomeScreen(),
      login: (context) => const LoginScreen(),
      signup: (context) => const SignupScreen(),
      home: (context) => const HomeScreen(),
      footballMatches: (context) => const FootballMatchesScreen(),

      qrTicket: (context) => const QRTicketScreen(),
      forgotPassword: (context) => const ForgotPasswordScreen(),
      resetPassword: (context) => const ResetPasswordScreen(),
      editProfile: (context) => const EditProfileScreen(),
      payment: (context) {
        final raw = ModalRoute.of(context)?.settings.arguments;

        if (raw is Map<String, dynamic>) {
          return PaymentScreen(
            match: raw['match'] ?? {},
            category: raw['category'] ?? '',
            amount: raw['amount'] ?? '75.00 EGP',
          );
        }

        return const PaymentScreen(
          match: {},
          category: '',
          amount: '75.00 EGP',
        );
      },
      paymentUpload: (context) => const UploadPaymentScreenshotScreen(),
      paymentUnderReview: (context) => const PaymentUnderReviewScreen(),
      adminLogin: (context) => const AdminLoginScreen(),
      adminDashboard: (context) => const AdminDashboardScreen(),
      adminTickets: (context) => const AdminTicketsScreen(),
      ticketsHistory: (context) => const TicketsHistoryScreen(),
      verification: (context) => const VerificationScreen(),

      staffScanTicket: (context) => const StaffHomeScreen(),
      staffScanner: (context) => const ScannerScreen(),
      staffSuccess: (context) => const SuccessScreen(),
      staffFailure: (context) => const FailureScreen(),
    };
  }

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case footballMatchDetail:
        final match = settings.arguments is Map<String, dynamic>
            ? settings.arguments as Map<String, dynamic>
            : null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) => FootballDetailScreen(match: match),
        );

      default:
        return null;
    }
  }
}
