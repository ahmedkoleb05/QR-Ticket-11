import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/colors.dart';
import '../../core/router/app_router.dart';
import '../../widgets/bottom_nav.dart';

class FootballDetailScreen extends StatefulWidget {
  final Map<String, dynamic>? match;

  const FootballDetailScreen({super.key, this.match});

  @override
  State<FootballDetailScreen> createState() =>
      _FootballDetailScreenState();
}

class _FootballDetailScreenState extends State<FootballDetailScreen>
    with SingleTickerProviderStateMixin {
  String selectedCategory = '';
  int selectedPrice = 0;

  List categories = [];

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    final match = widget.match ?? {};
    categories = match['categories'] ?? [];

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  void selectCategory(Map c) {
    setState(() {
      selectedCategory = c['name'];

      final p = c['price'];
      selectedPrice = p is int
          ? p
          : p is double
          ? p.toInt()
          : int.tryParse(p.toString()) ?? 0;
    });

    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final match = widget.match ?? {};

    final String team1 = match['team1'] ?? '';
    final String team2 = match['team2'] ?? '';

    final String logo1 = match['logo1'] ?? '';
    final String logo2 = match['logo2'] ?? '';

    final String date = match['date'] ?? '';
    final String time = match['time'] ?? '';
    final String comp = match['comp'] ?? '';

    return Scaffold(
      backgroundColor: white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.all(16.r),
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 42.w,
                      height: 42.w,
                      decoration: const BoxDecoration(
                        color: darkGreen,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.chevron_left,
                        color: white,
                        size: 26.r,
                      ),
                    ),
                  ),
                ),
              ),

              Container(
                margin: EdgeInsets.symmetric(horizontal: 16.w),
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Column(
                  children: [
                    Text(
                      comp,
                      style: TextStyle(
                        color: gray,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceEvenly,
                      children: [
                        _team(logo1, team1),
                        Column(
                          children: [
                            Text(
                              date,
                              style: TextStyle(
                                color: darkGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "KICK OFF",
                              style: TextStyle(
                                color: black,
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
                        _team(logo2, team2),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 25.h),

              ...categories.map((c) {
                final selected =
                    selectedCategory == c['name'];

                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.h),
                  child: GestureDetector(
                    onTap: () => selectCategory(c),
                    child: SizedBox(
                      width: 260.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color:
                          selected ? darkGreen : Colors.white,
                          borderRadius:
                          BorderRadius.circular(10.r),
                          border: Border.all(
                            color: darkGreen,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.event_seat,
                              color: selected
                                  ? white
                                  : darkGreen,
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              "${c['name']} (${c['price']} EGP)",
                              style: TextStyle(
                                color: selected
                                    ? white
                                    : darkGreen,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),

              SizedBox(height: 15.h),

              if (selectedPrice > 0)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: darkGreen,
                    borderRadius:
                    BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    "$selectedPrice EGP",
                    style: TextStyle(
                      color: white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              SizedBox(height: 20.h),

              SizedBox(
                height: 150.h,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (_, __) {
                    return Stack(
                      children: [
                        Center(
                          child: Image.asset(
                            'assets/studio/football.png',
                            width: 260.w,
                          ),
                        ),
                        if (selectedCategory
                            .contains("Left"))
                          _highlight(
                            Alignment.centerLeft,
                            Colors.blue,
                          ),
                        if (selectedCategory
                            .contains("Right"))
                          _highlight(
                            Alignment.centerRight,
                            Colors.orange,
                          ),
                        if (selectedCategory
                            .contains("VIP"))
                          _highlight(
                            Alignment.center,
                            Colors.red,
                          ),
                      ],
                    );
                  },
                ),
              ),

              SizedBox(height: 25.h),

              /// NEXT BUTTON FIXED
              ElevatedButton(
                onPressed: selectedCategory.isEmpty
                    ? null
                    : () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.payment,
                    arguments: {
                      'match': widget.match,
                      'category': selectedCategory,
                      'amount':
                      '$selectedPrice EGP',
                    },
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen,
                  disabledBackgroundColor:
                  Colors.grey.shade400,
                  padding: EdgeInsets.symmetric(
                    horizontal: 40.w,
                    vertical: 12.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  "Next",
                  style: TextStyle(
                    color: white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }

  Widget _team(String logo, String name) {
    return Column(
      children: [
        Image.asset(
          logo,
          width: 70.w,
          height: 70.w,
        ),
        SizedBox(height: 5.h),
        Text(
          name,
          style: TextStyle(
            color: black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _highlight(Alignment align, Color color) {
    return Align(
      alignment: align,
      child: Container(
        width: 80.w,
        margin: EdgeInsets.symmetric(
          horizontal: 30.w,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.4),
          borderRadius:
          BorderRadius.circular(20.r),
        ),
      ),
    );
  }
}