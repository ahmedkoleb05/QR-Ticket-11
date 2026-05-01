import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/colors.dart';

class MatchListCard extends StatelessWidget {
  final Map<String, dynamic> match;
  final String competitionLabel;
  final String detailRoute;

  const MatchListCard({
    super.key,
    required this.match,
    required this.competitionLabel,
    required this.detailRoute,
  });

  @override
  Widget build(BuildContext context) {
    final bool isClosed = match['isClosed'] ?? false;

    /// 🔥 SAFE DATA
    final String team1Name = match['team1']?.toString() ?? '';
    final String team2Name = match['team2']?.toString() ?? '';

    final String team1Logo = match['logo1']?.toString() ?? '';
    final String team2Logo = match['logo2']?.toString() ?? '';

    final String date = match['date']?.toString() ?? '';
    final String time = match['time']?.toString() ?? '';

    return Container(
      margin: EdgeInsets.only(bottom: 24.h),
      decoration: BoxDecoration(
        color: const Color(0xA60C892D),
        borderRadius: BorderRadius.circular(20.r),
      ),
      padding: EdgeInsets.all(16.r),
      child: Column(
        children: [
          /// 🏆 League
          Text(
            competitionLabel,
            style: TextStyle(
              color: gray,
              fontSize: 14.sp,
            ),
          ),

          SizedBox(height: 4.h),

          /// 📅 Date
          Text(
            date,
            style: TextStyle(
              color: darkGreen,
              fontSize: 17.sp,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 8.h),

          /// ⚽ Teams + Time
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              /// 🔴 Team 1
              Column(
                children: [
                  Image.asset(
                    team1Logo,
                    width: 64.w,
                    height: 64.w,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(Icons.image),
                  ),
                  SizedBox(height: 4.h),
                  Text(team1Name,
                      style: TextStyle(color: black, fontSize: 12.sp)),
                ],
              ),

              /// ⏰ Time
              Column(
                children: [
                  Text(
                    'KICK OFF',
                    style: TextStyle(
                      color: black,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    time,
                    style: TextStyle(
                      color: black,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              /// 🔵 Team 2
              Column(
                children: [
                  Image.asset(
                    team2Logo,
                    width: 64.w,
                    height: 64.w,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(Icons.image),
                  ),
                  SizedBox(height: 4.h),
                  Text(team2Name,
                      style: TextStyle(color: black, fontSize: 12.sp)),
                ],
              ),
            ],
          ),

          SizedBox(height: 10.h),

          /// 🔘 Button
          SizedBox(
            width: 160.w,
            child: ElevatedButton(
              onPressed: isClosed
                  ? null
                  : () => Navigator.pushNamed(
                context,
                detailRoute,
                arguments: match,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                isClosed ? Colors.grey : darkGreen,
                foregroundColor: white,
                padding: EdgeInsets.symmetric(vertical: 10.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
              child: Text(
                isClosed ? 'Booking Closed' : 'Buy Ticket',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}