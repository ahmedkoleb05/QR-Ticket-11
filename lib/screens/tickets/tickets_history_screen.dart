import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/colors.dart';
import '../../core/router/app_router.dart';
import '../../widgets/bottom_nav.dart';

class TicketsHistoryScreen extends StatelessWidget {
  const TicketsHistoryScreen({super.key});

  Stream<QuerySnapshot> getUserTickets() {
    final user = FirebaseAuth.instance.currentUser;

    return FirebaseFirestore.instance
        .collection('payment_requests')
        .where('userId', isEqualTo: user?.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: white,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left, color: white, size: 28.r),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Tickets History',
          style: TextStyle(
            color: white,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20.r),
            bottomRight: Radius.circular(20.r),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: getUserTickets(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No tickets yet"));
          }

          return ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              return TicketHistoryItem(ticket: data);
            },
          );
        },
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}

class TicketHistoryItem extends StatelessWidget {
  final Map<String, dynamic> ticket;

  const TicketHistoryItem({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    /// 🔥 Safe data handling
    final match = ticket['match'] as Map<String, dynamic>? ?? {};

    final team1 = match['team1Name'] ?? 'Unknown Team';
    final team2 = match['team2Name'] ?? 'Unknown Team';

    final date = match['date'] ?? 'No Date';
    final time = match['time'] ?? '';

    final amount = ticket['amount'] ?? '0 EGP';
    final category = ticket['category'] ?? 'Unknown';
    final status = ticket['status'] ?? 'unknown';

    /// 🔥 VS Text Fix
    final vsText = (team1 == 'Unknown Team' && team2 == 'Unknown Team')
        ? 'Match data unavailable'
        : '$team1 vs $team2';

    /// 🔥 Status Style
    Color statusColor;
    String statusText;

    switch (status) {
      case 'accepted':
        statusColor = Colors.green;
        statusText = 'Completed';
        break;
      case 'pending':
        statusColor = Colors.blue;
        statusText = 'Under Review';
        break;
      case 'rejected':
        statusColor = Colors.red;
        statusText = 'Rejected';
        break;
      default:
        statusColor = Colors.grey;
        statusText = 'Unknown';
    }

    return GestureDetector(
      onTap: () {
        /// 🔥 افتح QR لو accepted
        if (status == 'accepted') {
          Navigator.pushNamed(
            context,
            AppRoutes.qrTicket,
            arguments: {
              'ticket': ticket,
            },
          );
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🟢 Status
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            SizedBox(height: 8.h),

            /// ⚽ Teams
            Text(
              vsText,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: black,
              ),
            ),

            SizedBox(height: 6.h),

            /// 📅 Date
            Text(
              "$date $time",
              style: TextStyle(
                fontSize: 14.sp,
                color: gray,
              ),
            ),

            SizedBox(height: 6.h),

            /// 💰 Price
            Text(
              "Price: $amount",
              style: TextStyle(
                fontSize: 14.sp,
                color: black,
              ),
            ),

            SizedBox(height: 6.h),

            /// 🪑 Category
            Text(
              category,
              style: TextStyle(
                fontSize: 14.sp,
                color: darkGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}