import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/colors.dart';
import '../../core/router/app_router.dart';

class SuccessScreen extends StatefulWidget {
  const SuccessScreen({super.key});

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen> {
  @override
  void initState() {
    super.initState();

    SystemSound.play(SystemSoundType.click);
    HapticFeedback.heavyImpact();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    final String ticketId = args is String ? args : '';

    if (ticketId.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('No Ticket ID Provided'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: white,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: white, size: 20.r),
          onPressed: () {
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.staffScanTicket,
                  (route) => false,
            );
          },
        ),
        title: Text(
          'Scan Success',
          style: TextStyle(
            color: white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),

      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('payment_requests')
            .doc(ticketId)
            .get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.data!.exists) {
            return const Center(
              child: Text('Ticket Not Found'),
            );
          }

          final ticket =
          snapshot.data!.data() as Map<String, dynamic>;

          final match =
              ticket['match'] as Map<String, dynamic>? ?? {};

          final team1 =
              match['team1Name'] ?? match['team1'] ?? 'Unknown Team';

          final team2 =
              match['team2Name'] ?? match['team2'] ?? 'Unknown Team';

          final date =
              match['date'] ?? ticket['date'] ?? 'No Date';

          final time =
              match['time'] ?? ticket['time'] ?? '--';

          final category =
              ticket['category'] ?? 'Unknown';

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 30.w),
            child: Column(
              children: [
                SizedBox(height: 60.h),

                Container(
                  width: 140.w,
                  height: 140.w,
                  decoration: const BoxDecoration(
                    color: Color(0xFFC8E6C9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: darkGreen,
                    size: 90.r,
                  ),
                ),

                SizedBox(height: 30.h),

                Text(
                  'Ticket Valid ✅',
                  style: TextStyle(
                    color: darkGreen,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 12.h),

                Text(
                  'Access granted',
                  style: TextStyle(
                    color: gray,
                    fontSize: 16.sp,
                  ),
                ),

                SizedBox(height: 40.h),

                Container(
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    color: bgColor.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Column(
                    children: [
                      _row('Ticket ID', ticketId),
                      const Divider(),
                      _row('Match', '$team1 vs $team2'),
                      const Divider(),
                      _row('Date', date),
                      const Divider(),
                      _row('Time', time),
                      const Divider(),
                      _row('Category', category),
                    ],
                  ),
                ),

                const Spacer(),

                SizedBox(
                  width: double.infinity,
                  height: 55.h,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.staffScanTicket,
                            (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkGreen,
                      foregroundColor: white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14.r),
                      ),
                    ),
                    child: Text(
                      'Scan Another',
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 20.h),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: gray),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}