import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/constants/colors.dart';
import '../../widgets/bottom_nav.dart';

class QRTicketScreen extends StatelessWidget {
  const QRTicketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final ticket = args?['ticket'] as Map<String, dynamic>?;

    if (ticket == null) {
      return const Scaffold(
        body: Center(child: Text("No ticket data")),
      );
    }

    final match = ticket['match'] ?? {};

    final team1 =
        match['team1Name'] ?? match['team1'] ?? match['homeTeam'] ?? '';
    final team2 =
        match['team2Name'] ?? match['team2'] ?? match['awayTeam'] ?? '';

    final comp = match['comp'] ?? '';
    final date = match['date'] ?? '';
    final time = match['time'] ?? '';

    final category = ticket['category'] ?? 'Unknown';
    final amount = ticket['amount'] ?? '';
    final ticketId = ticket['ticketId'] ?? '';

    return Scaffold(
      backgroundColor: white,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 40.h),

            Text(
              'Payment Approved ✓',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: black,
              ),
            ),

            SizedBox(height: 20.h),

            Column(
              children: [
                Text(
                  comp,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  "$team1 vs $team2",
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  "$date - $time",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: black,
                  ),
                ),
              ],
            ),

            SizedBox(height: 25.h),

            Expanded(
              child: Center(
                child: StreamBuilder<int>(
                  stream: Stream.periodic(
                    const Duration(seconds: 10),
                        (x) => x,
                  ),
                  builder: (context, snapshot) {
                    final currentWindow =
                        DateTime.now().millisecondsSinceEpoch ~/ 10000;

                    final dynamicQR = jsonEncode({
                      'ticketId': ticketId,
                      'window': currentWindow,
                    });

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        QrImageView(
                          data: dynamicQR,
                          version: QrVersions.auto,
                          size: 260.w,
                          backgroundColor: Colors.white,
                        ),

                        SizedBox(height: 20.h),

                        Text(
                          category,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: darkGreen,
                          ),
                        ),

                        SizedBox(height: 6.h),

                        Text(
                          amount,
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: black,
                          ),
                        ),

                        SizedBox(height: 20.h),

                        Text(
                          'QR refreshes every 10 seconds 🔄',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}