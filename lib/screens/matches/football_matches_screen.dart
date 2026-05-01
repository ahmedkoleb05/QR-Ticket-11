import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/colors.dart';
import '../../core/router/app_router.dart';
import '../../widgets/back_button.dart';
import '../../widgets/bottom_nav.dart';
import 'match_list_card.dart';

class FootballMatchesScreen extends StatelessWidget {
  const FootballMatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: white,
      body: SafeArea(
        child: Column(
          children: [
            /// 🔙 Back Button
            Align(
              alignment: Alignment.centerLeft,
              child: const CustomBackButton(),
            ),

            /// 📋 Matches List (Firebase)
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('matches') // ⚠️ نفس اسم الكولكشن عندك
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text("No matches available"),
                    );
                  }

                  final matches = snapshot.data!.docs;

                  return ListView.builder(
                    padding: EdgeInsets.symmetric(
                        horizontal: 20.w, vertical: 8.h),
                    itemCount: matches.length,
                    itemBuilder: (context, index) {
                      final m = matches[index].data()
                      as Map<String, dynamic>;

                      /// 🔥 نفس الشكل بتاعك بدون تغيير
                      return MatchListCard(
                        match: m,

                        /// ✅ مربوط بـ Firebase
                        competitionLabel: m['comp'] ?? '',

                        detailRoute:
                        AppRoutes.footballMatchDetail,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      /// 🔻 Bottom Nav
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}