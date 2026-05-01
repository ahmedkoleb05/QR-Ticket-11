import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/colors.dart';
import '../../core/router/app_router.dart';

class StaffHomeScreen extends StatelessWidget {
  const StaffHomeScreen({super.key});

  DateTime get todayStart {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Stream<int> totalScans() {
    return FirebaseFirestore.instance
        .collection('scan_logs')
        .where(
      'createdAt',
      isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart),
    )
        .snapshots()
        .map((s) => s.docs.length);
  }

  Stream<int> successScans() {
    return FirebaseFirestore.instance
        .collection('scan_logs')
        .where('status', isEqualTo: 'success')
        .where(
      'createdAt',
      isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart),
    )
        .snapshots()
        .map((s) => s.docs.length);
  }

  Stream<int> failedScans() {
    return FirebaseFirestore.instance
        .collection('scan_logs')
        .where('status', isEqualTo: 'failed')
        .where(
      'createdAt',
      isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart),
    )
        .snapshots()
        .map((s) => s.docs.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: white,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'Scan Ticket',
          style: TextStyle(
            color: white,
            fontSize: 25.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: Padding(
          padding: EdgeInsets.zero,
          child: Image.asset(
            'assets/image/ball.png',
            width: 60,
            height: 60,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: white, size: 24.r),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                    (route) => false,
              );
            },
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20.r),
            bottomRight: Radius.circular(20.r),
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10.h),

            /// QR Button
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.staffScanner);
                    },
                    child: Container(
                      padding: EdgeInsets.all(30.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFFB5FFAE).withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(15.r),
                      ),
                      child: Container(
                        width: 180.w,
                        height: 160.w,
                        padding: EdgeInsets.all(20.r),
                        child: Icon(
                          Icons.qr_code_scanner,
                          size: 110.r,
                          color: darkGreen,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'Scan QR Code',
                    style: TextStyle(
                      fontSize: 25.sp,
                      fontWeight: FontWeight.bold,
                      color: black,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Tap to scan tickets',
                    style: TextStyle(
                      fontSize: 20.sp,
                      color: gray,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 40.h),

            _statsCard(
              title: 'Total Tickets Today',
              subtitle: 'All scan attempts',
              stream: totalScans(),
              color: black,
            ),

            SizedBox(height: 14.h),

            _statsCard(
              title: 'Successful Scans',
              subtitle: 'Accepted entries',
              stream: successScans(),
              color: Colors.green,
            ),

            SizedBox(height: 14.h),

            _statsCard(
              title: 'Failed Scans',
              subtitle: 'Rejected / Invalid',
              stream: failedScans(),
              color: Colors.red,
            ),

            SizedBox(height: 18.h),

            StreamBuilder<int>(
              stream: successScans(),
              builder: (context, successSnap) {
                return StreamBuilder<int>(
                  stream: totalScans(),
                  builder: (context, totalSnap) {
                    final success = successSnap.data ?? 0;
                    final total = totalSnap.data ?? 0;

                    final rate = total == 0 ? 0 : (success / total) * 100;

                    return Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(18.r),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: darkGreen),
                      ),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Success Rate',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${rate.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.bold,
                              color: darkGreen,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),

            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _statsCard({
    required String title,
    required String subtitle,
    required Stream<int> stream,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: darkGreen, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.bar_chart, color: darkGreen, size: 28.r),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: gray,
                  ),
                ),
              ],
            ),
          ),
          StreamBuilder<int>(
            stream: stream,
            builder: (context, snapshot) {
              return Text(
                '${snapshot.data ?? 0}',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}