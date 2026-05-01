import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/colors.dart';
import '../../widgets/admin_shared_widgets.dart';

class AddMatchScreen extends StatefulWidget {
  const AddMatchScreen({super.key});

  @override
  State<AddMatchScreen> createState() => _AddMatchScreenState();
}

/// 🔥 Category Model
class Category {
  String name;
  TextEditingController capacityController = TextEditingController();
  TextEditingController priceController = TextEditingController();

  Category(this.name);
}

class _AddMatchScreenState extends State<AddMatchScreen> {
  final _compController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _quantityController = TextEditingController();

  bool isLoading = false;

  Team? selectedHomeTeam;
  Team? selectedAwayTeam;

  final Map<String, String> teamsMap = {
    'Al Ahly': 'assets/teamfootball/Al_Ahly.png',
    'Zamalek': 'assets/teamfootball/Zamalek.png',
    'Ismaily': 'assets/teamfootball/Ismaili.png',
    'Al Masry': 'assets/teamfootball/Al-Masry.png',
    'Smouha': 'assets/teamfootball/Smouha.png',
  };

  final List<Category> categories = [
    Category('Cat3 Left'),
    Category('Cat3 Right'),
    Category('VIP'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: white,
      appBar: adminGreenAppBar('Add Match', context),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.r),
        child: Column(
          children: [
            Text('Add New Match',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),

            SizedBox(height: 24.h),

            /// 🔥 FORM
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                border: Border.all(color: black.withValues(alpha: 0.1)),
                borderRadius: BorderRadius.circular(15.r),
              ),
              child: Column(
                children: [
                  _buildFormField('Competition', _compController),
                  SizedBox(height: 16.h),

                  Row(
                    children: [
                      Expanded(child: _buildTeamSelector(true)),
                      SizedBox(width: 12.w),
                      Expanded(child: _buildTeamSelector(false)),
                    ],
                  ),

                  SizedBox(height: 16.h),

                  Row(
                    children: [
                      Expanded(
                        child: _buildFormField(
                          'Date',
                          _dateController,
                          readOnly: true,
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2101),
                            );
                            if (pickedDate != null) {
                              _dateController.text =
                              "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                            }
                          },
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildFormField(
                          'Time',
                          _timeController,
                          readOnly: true,
                          onTap: () async {
                            TimeOfDay? pickedTime =
                            await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                            );
                            if (pickedTime != null) {
                              _timeController.text =
                                  pickedTime.format(context);
                            }
                          },
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16.h),

                  _buildFormField('Total Capacity', _quantityController),

                  SizedBox(height: 16.h),

                  /// 🔥 Categories
                  Column(
                    children: categories.map((c) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: Row(
                          children: [
                            Expanded(child: Text(c.name)),

                            /// Capacity
                            Expanded(
                              child: TextField(
                                controller: c.capacityController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                decoration: const InputDecoration(
                                  hintText: 'Cap',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),

                            SizedBox(width: 10.w),

                            /// Price
                            Expanded(
                              child: TextField(
                                controller: c.priceController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                decoration: const InputDecoration(
                                  hintText: 'Price',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            SizedBox(height: 40.h),

            /// 🔥 BUTTON
            SizedBox(
              width: double.infinity,
              height: 52.h,
              child: ElevatedButton(
                onPressed: isLoading ? null : _createMatch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen,
                  foregroundColor: white,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Create Match'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔥 CREATE MATCH
  Future<void> _createMatch() async {
    int totalCapacity = int.tryParse(_quantityController.text) ?? 0;

    int categoriesSum = categories.fold(
      0,
          (sum, c) =>
      sum + (int.tryParse(c.capacityController.text) ?? 0),
    );

    if (totalCapacity == 0) return _showError('Enter capacity');
    if (categoriesSum > totalCapacity) {
      return _showError('Categories exceed total');
    }
    if (selectedHomeTeam == null || selectedAwayTeam == null) {
      return _showError('Select teams');
    }

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('matches').add({
        'comp': _compController.text,
        'time': _timeController.text,
        'date': _dateController.text,

        'team1': selectedHomeTeam!.name,
        'team2': selectedAwayTeam!.name,

        'logo1': selectedHomeTeam!.logo,
        'logo2': selectedAwayTeam!.logo,

        'availableSeats': totalCapacity,
        'soldSeats': 0,

        'categories': categories.map((c) => {
          'name': c.name,
          'capacity':
          int.tryParse(c.capacityController.text) ?? 0,
          'price':
          int.tryParse(c.priceController.text) ?? 0,
          'sold': 0,
        }).toList(),

        'isClosed': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      Navigator.pop(context);
    } catch (e) {
      _showError('Error: $e');
    }

    setState(() => isLoading = false);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _buildTeamSelector(bool isHome) {
    Team? selected = isHome ? selectedHomeTeam : selectedAwayTeam;

    return GestureDetector(
      onTap: () async {
        final result = await showModalBottomSheet<Team>(
          context: context,
          builder: (_) {
            return ListView(
              children: teamsMap.entries.map((e) {
                final t = Team(name: e.key, logo: e.value);
                return ListTile(
                  leading: Image.asset(t.logo, width: 30),
                  title: Text(t.name),
                  onTap: () => Navigator.pop(context, t),
                );
              }).toList(),
            );
          },
        );

        if (result != null) {
          setState(() {
            if (isHome) {
              selectedHomeTeam = result;
            } else {
              selectedAwayTeam = result;
            }
          });
        }
      },
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          border: Border.all(color: Colors.black26),
          borderRadius: BorderRadius.circular(8),
        ),
        child: selected == null
            ? const Text('Select Team')
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(selected.logo, width: 24),
            const SizedBox(width: 8),
            Text(selected.name),
          ],
        ),
      ),
    );
  }

  Widget _buildFormField(String label, TextEditingController controller,
      {bool readOnly = false, VoidCallback? onTap}) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      decoration: InputDecoration(labelText: label),
    );
  }
}

/// 🔥 TEAM MODEL
class Team {
  final String name;
  final String logo;

  Team({required this.name, required this.logo});
}