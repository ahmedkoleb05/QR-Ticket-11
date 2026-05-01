import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/colors.dart';
import '../../widgets/admin_shared_widgets.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final customerNameController = TextEditingController();
  final customerEmailController = TextEditingController();
  final customerPhoneController = TextEditingController();
  final customerPasswordController = TextEditingController();
  final customerConfirmController = TextEditingController();

  final employeeNameController = TextEditingController();
  final employeeEmailController = TextEditingController();
  final employeePasswordController = TextEditingController();
  final employeeConfirmController = TextEditingController();

  bool _obscureCustPass = true;
  bool _obscureCustConfirm = true;
  bool _obscureEmpPass = true;
  bool _obscureEmpConfirm = true;

  DateTime? _dob;

  Future<UserCredential> _createUserWithoutAffectingAdmin({
    required String email,
    required String password,
  }) async {
    final secondaryApp = await Firebase.initializeApp(
      name: 'SecondaryApp_${DateTime.now().millisecondsSinceEpoch}',
      options: Firebase.app().options,
    );

    try {
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

      final cred = await secondaryAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await secondaryAuth.signOut();

      return cred;
    } finally {
      await secondaryApp.delete();
    }
  }

  bool _validateCustomer() {
    if (customerNameController.text.trim().isEmpty ||
        customerEmailController.text.trim().isEmpty ||
        customerPhoneController.text.trim().isEmpty ||
        customerPasswordController.text.trim().isEmpty ||
        customerConfirmController.text.trim().isEmpty ||
        _dob == null) {
      _snack('All customer fields are required');
      return false;
    }

    if (customerPasswordController.text != customerConfirmController.text) {
      _snack('Customer passwords do not match');
      return false;
    }

    return true;
  }

  bool _validateEmployee() {
    if (employeeNameController.text.trim().isEmpty ||
        employeeEmailController.text.trim().isEmpty ||
        employeePasswordController.text.trim().isEmpty ||
        employeeConfirmController.text.trim().isEmpty) {
      _snack('All employee fields are required');
      return false;
    }

    if (employeePasswordController.text != employeeConfirmController.text) {
      _snack('Employee passwords do not match');
      return false;
    }

    return true;
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  Future<void> _createCustomer() async {
    if (!_validateCustomer()) return;

    try {
      final cred = await _createUserWithoutAffectingAdmin(
        email: customerEmailController.text.trim(),
        password: customerPasswordController.text.trim(),
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .set({
        'name': customerNameController.text.trim(),
        'email': customerEmailController.text.trim(),
        'phone': customerPhoneController.text.trim(),
        'dob': '${_dob!.year}/${_dob!.month}/${_dob!.day}',
        'role': 'customer',
        'status': 'active',
      });

      _snack('Customer Created Successfully');

      customerNameController.clear();
      customerEmailController.clear();
      customerPhoneController.clear();
      customerPasswordController.clear();
      customerConfirmController.clear();
      _dob = null;

      setState(() {});
    } catch (e) {
      _snack('Error: $e');
    }
  }

  Future<void> _createEmployee() async {
    if (!_validateEmployee()) return;

    try {
      final cred = await _createUserWithoutAffectingAdmin(
        email: employeeEmailController.text.trim(),
        password: employeePasswordController.text.trim(),
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .set({
        'name': employeeNameController.text.trim(),
        'email': employeeEmailController.text.trim(),
        'role': 'employee',
        'status': 'active',
      });

      _snack('Employee Created Successfully');

      employeeNameController.clear();
      employeeEmailController.clear();
      employeePasswordController.clear();
      employeeConfirmController.clear();

      setState(() {});
    } catch (e) {
      _snack('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: white,
      appBar: adminGreenAppBar(
        'Create Employee & Customer Account',
        context,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Customer Account',
              style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 14.h),

            TextField(
              controller: customerNameController,
              decoration: adminPillDec(
                icon: Icons.person_outline,
                hint: 'Your Name',
              ),
            ),
            SizedBox(height: 12.h),

            TextField(
              controller: customerEmailController,
              decoration: adminPillDec(
                icon: Icons.mail_outline,
                hint: 'Email',
              ),
            ),
            SizedBox(height: 12.h),

            TextField(
              controller: customerPhoneController,
              decoration: adminPillDec(
                icon: Icons.phone_outlined,
                hint: 'Phone',
              ),
            ),
            SizedBox(height: 12.h),

            GestureDetector(
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: DateTime(2000),
                  firstDate: DateTime(1950),
                  lastDate: DateTime.now(),
                );

                if (d != null) {
                  setState(() => _dob = d);
                }
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 13.h,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: darkGreen),
                  borderRadius: BorderRadius.circular(50.r),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: darkGreen),
                    SizedBox(width: 10.w),
                    Text(
                      _dob == null
                          ? 'Date of Birth'
                          : '${_dob!.year}/${_dob!.month}/${_dob!.day}',
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 12.h),

            TextField(
              controller: customerPasswordController,
              obscureText: _obscureCustPass,
              decoration: adminPillDec(
                icon: Icons.lock,
                hint: 'Password',
                suffix: IconButton(
                  icon: Icon(
                    _obscureCustPass
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureCustPass = !_obscureCustPass;
                    });
                  },
                ),
              ),
            ),

            SizedBox(height: 12.h),

            TextField(
              controller: customerConfirmController,
              obscureText: _obscureCustConfirm,
              decoration: adminPillDec(
                icon: Icons.lock,
                hint: 'Confirm Password',
                suffix: IconButton(
                  icon: Icon(
                    _obscureCustConfirm
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureCustConfirm = !_obscureCustConfirm;
                    });
                  },
                ),
              ),
            ),

            SizedBox(height: 20.h),

            Center(
              child: adminGreenSaveBtn('Save', _createCustomer),
            ),

            SizedBox(height: 30.h),
            Divider(),
            SizedBox(height: 20.h),

            Text(
              'Employee Account',
              style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 14.h),

            TextField(
              controller: employeeNameController,
              decoration: adminPillDec(
                icon: Icons.person_outline,
                hint: 'Your Name',
              ),
            ),

            SizedBox(height: 12.h),

            TextField(
              controller: employeeEmailController,
              decoration: adminPillDec(
                icon: Icons.mail_outline,
                hint: 'Email',
              ),
            ),

            SizedBox(height: 12.h),

            TextField(
              controller: employeePasswordController,
              obscureText: _obscureEmpPass,
              decoration: adminPillDec(
                icon: Icons.lock,
                hint: 'Password',
                suffix: IconButton(
                  icon: Icon(
                    _obscureEmpPass
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureEmpPass = !_obscureEmpPass;
                    });
                  },
                ),
              ),
            ),

            SizedBox(height: 12.h),

            TextField(
              controller: employeeConfirmController,
              obscureText: _obscureEmpConfirm,
              decoration: adminPillDec(
                icon: Icons.lock,
                hint: 'Confirm Password',
                suffix: IconButton(
                  icon: Icon(
                    _obscureEmpConfirm
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureEmpConfirm = !_obscureEmpConfirm;
                    });
                  },
                ),
              ),
            ),

            SizedBox(height: 20.h),

            Center(
              child: adminGreenSaveBtn('Save', _createEmployee),
            ),
          ],
        ),
      ),
    );
  }
}