import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/colors.dart';
import '../../widgets/admin_shared_widgets.dart';
import 'add_match_screen.dart';
import 'ticket_management_screen.dart';

class MatchManagementScreen extends StatelessWidget {
  const MatchManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: white,
      appBar: adminGreenAppBar('Match Management', context),
      body: Column(
        children: [
          /// 🔥 ADD BUTTON
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddMatchScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkGreen,
                    foregroundColor: white,
                  ),
                  child: Row(
                    children: [
                      Text('Add Match'),
                      SizedBox(width: 8.w),
                      Icon(Icons.add),
                    ],
                  ),
                ),
              ],
            ),
          ),

          /// 🔥 STATS + LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('matches')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                /// 🔥 CALCULATIONS
                final now = DateTime.now();

                final todayMatches = docs.where((d) {
                  final dateString = d['date']; // "24/4/2026"

                  final parts = dateString.split('/');

                  final matchDate = DateTime(
                    int.parse(parts[2]), // year
                    int.parse(parts[1]), // month
                    int.parse(parts[0]), // day
                  );

                  return matchDate.year == now.year &&
                      matchDate.month == now.month &&
                      matchDate.day == now.day;
                }).length.toString();

                final totalMatches = docs.length.toString();

                return Column(
                  children: [
                    /// 🔥 STATS
                    Padding(
                      padding:
                      EdgeInsets.symmetric(horizontal: 23.w, vertical: 10.h),
                      child: Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              label: "Today's Matches",
                              value: todayMatches,
                            ),
                          ),
                          SizedBox(width: 20.w),
                          Expanded(
                            child: _StatCard(
                              label: 'Total Matches',
                              value: totalMatches,
                            ),
                          ),
                        ],
                      ),
                    ),

                    /// 🔥 LIST
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        itemCount: docs.length,
                        itemBuilder: (_, i) {
                          final doc = docs[i];
                          final m = doc.data() as Map<String, dynamic>;

                          return Container(
                            margin: EdgeInsets.only(bottom: 14.h),
                            padding: EdgeInsets.all(12.r),
                            decoration: BoxDecoration(
                              border:
                              Border.all(color: const Color(0xffC4C4C4)),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                /// 🔥 DELETE
                                Positioned(
                                  left: -15.w,
                                  top: -15.h,
                                  child: IconButton(
                                    icon: Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () {
                                      FirebaseFirestore.instance
                                          .collection('matches')
                                          .doc(doc.id)
                                          .delete();
                                    },
                                  ),
                                ),

                                /// 🔥 CLOSE BOOKING
                                Positioned(
                                  left: 20.w,
                                  top: -15.h,
                                  child: IconButton(
                                    icon: Icon(
                                      m['isClosed'] == true
                                          ? Icons.lock
                                          : Icons.lock_open,
                                      color: Colors.orange,
                                    ),
                                    onPressed: () {
                                      FirebaseFirestore.instance
                                          .collection('matches')
                                          .doc(doc.id)
                                          .update({
                                        'isClosed': !(m['isClosed'] ?? false)
                                      });
                                    },
                                  ),
                                ),

                                /// 🔥 DATE
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8.w, vertical: 4.h),
                                    decoration: BoxDecoration(
                                        color: darkGreen,
                                        borderRadius:
                                        BorderRadius.circular(6.r)),
                                    child: Row(
                                      children: [
                                        Text(m['date'],
                                            style: TextStyle(
                                                color: white,
                                                fontSize: 11.sp)),
                                        SizedBox(width: 4.w),
                                        Icon(Icons.calendar_today,
                                            size: 11, color: white),
                                      ],
                                    ),
                                  ),
                                ),

                                /// 🔥 CONTENT
                                Column(
                                  children: [
                                    _greenTag(m['comp']),
                                    SizedBox(height: 8.h),

                                    /// TIME
                                    Text(m['time'],
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),

                                    SizedBox(height: 8.h),

                                    /// TEAMS
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      children: [
                                        Column(
                                          children: [
                                            _logoImg(m['logo1']),
                                            Text(m['team1']),
                                          ],
                                        ),
                                        SizedBox(width: 16.w),
                                        Text('— vs —'),
                                        SizedBox(width: 16.w),
                                        Column(
                                          children: [
                                            _logoImg(m['logo2']),
                                            Text(m['team2']),
                                          ],
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 10.h),

                                    /// 🔥 CATEGORIES
                                    if (m['categories'] != null)
                                      Wrap(
                                        spacing: 6,
                                        children: (m['categories'] as List)
                                            .map((c) {
                                          return Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 8.w, vertical: 4.h),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade200,
                                              borderRadius:
                                              BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              "${c['name']} (${c['capacity']})",
                                              style: TextStyle(fontSize: 10.sp),
                                            ),
                                          );
                                        }).toList(),
                                      ),

                                    SizedBox(height: 6.h),

                                    /// 🔥 CLOSED LABEL
                                    if (m['isClosed'] == true)
                                      Text(
                                        "Booking Closed",
                                        style: TextStyle(
                                            color: Colors.red,
                                            fontWeight: FontWeight.bold),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _logoImg(String p) => Image.asset(
    p,
    width: 44.w,
    height: 44.w,
    errorBuilder: (_, __, ___) =>
        Icon(Icons.sports_soccer, size: 30, color: darkGreen),
  );

  Widget _greenTag(String t) => Container(
    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
    decoration: BoxDecoration(
        color: darkGreen, borderRadius: BorderRadius.circular(6)),
    child: Text(t, style: TextStyle(color: white)),
  );
}

/// 🔥 STAT CARD
class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          SizedBox(height: 6),
          Text(value,
              style:
              TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}