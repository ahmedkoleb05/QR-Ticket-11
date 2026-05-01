import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/router/app_router.dart';

class PaymentUnderReviewScreen extends StatefulWidget {
  const PaymentUnderReviewScreen({super.key});

  @override
  State<PaymentUnderReviewScreen> createState() =>
      _PaymentUnderReviewScreenState();
}

class _PaymentUnderReviewScreenState extends State<PaymentUnderReviewScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final ticketId = args?['ticketId'];

    if (ticketId == null) {
      return const Scaffold(
        body: Center(child: Text("No ticket found")),
      );
    }

    return Scaffold(
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('payment_requests')
            .doc(ticketId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>?;
          if (data == null) {
            return const Center(child: Text("No data"));
          }

          final status = data['status'];

          /// ✅ Accepted
          if (!_navigated && status == 'accepted') {
            _navigated = true;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.qrTicket,
                arguments: {
                  'ticket': data,
                },
              );
            });
          }

          /// ❌ Rejected (🔥 هنا التعديل المهم)
          if (!_navigated && status == 'rejected') {
            _navigated = true;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.paymentUpload,
                arguments: {
                  'status': 'rejected',
                  'match': data['match'],
                  'category': data['category'],
                  'amount': data['amount'],
                },
              );
            });
          }

          /// UI
          return SafeArea(
            child: Center(
              child: Column(
                children: [
                  const SizedBox(height: 57),
                  const Text(
                    'Payment Under Review',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 200),
                  const Text(
                    'Waiting for admin approval',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (_, __) {
                      return Transform.rotate(
                        angle: _controller.value * 2 * math.pi,
                        child: CustomPaint(
                          size: const Size(112, 112),
                          painter:
                          _DashedCirclePainter(color: Colors.green),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const int dashCount = 10;
    const double gapFraction = 0.4;

    final radius = size.width / 2 - 4;

    const fullAngle = 2 * math.pi;
    final dashAngle = fullAngle / dashCount * (1 - gapFraction);
    final gapAngle = fullAngle / dashCount * gapFraction;

    double startAngle = 0;

    for (int i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(size.width / 2, size.height / 2),
          radius: radius,
        ),
        startAngle,
        dashAngle,
        false,
        paint,
      );

      startAngle += dashAngle + gapAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}