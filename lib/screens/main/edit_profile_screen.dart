import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/colors.dart';
import '../../widgets/bottom_nav.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  static const double actionButtonVerticalPadding = 8;
  static const double actionButtonHorizontalPadding = 14;
  static const double actionButtonFontSize = 13;
  static const double actionButtonBorderRadius = 0;
  static const double actionButtonsRowHorizontalInset = 50;

  /// لون وحجم نص الحقول (Username, Email, …).
  static TextStyle get fieldInputStyle => TextStyle(
    color: darkGreen,
    fontSize: 14.sp,
  );

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();

}

class _EditProfileScreenState extends State<EditProfileScreen> {
  bool _obscurePassword = true;
  bool isLoading = true;

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  final _usernameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();

  final Set<FocusNode> _clearedOnFocus = {};

  @override
  void initState() {
    super.initState();

    loadUserData(); // 👈 ضيفها هنا

    void bind(FocusNode node, TextEditingController c) {
      node.addListener(() {
        if (!_clearedOnFocus.contains(node) && node.hasFocus) {
          _clearedOnFocus.add(node);
        }
      });
    }

    bind(_usernameFocus, _usernameController);
    bind(_emailFocus, _emailController);
    bind(_phoneFocus, _phoneController);
    bind(_passwordFocus, _passwordController);
  }

  InputDecoration _fieldDecoration({
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: darkGreen, size: 20.r),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: white,
      contentPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: const BorderSide(color: darkGreen, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: const BorderSide(color: darkGreen, width: 2),
      ),
    );
  }

  ButtonStyle _profileActionButtonStyle(Color background) {
    return ElevatedButton.styleFrom(
      backgroundColor: background,
      foregroundColor: white,
      elevation: 0,
      padding: EdgeInsets.symmetric(
        vertical: EditProfileScreen.actionButtonVerticalPadding.h,
        horizontal: EditProfileScreen.actionButtonHorizontalPadding.w,
      ),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          EditProfileScreen.actionButtonBorderRadius.r,
        ),
      ),
      textStyle: TextStyle(
        fontSize: EditProfileScreen.actionButtonFontSize.sp,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: EdgeInsets.only(bottom: 0.h),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      );

  @override
  void dispose() {
    _usernameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  Future<void> loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final data = doc.data();

      setState(() {
        _usernameController.text = data?['name'] ?? '';
        _emailController.text = user.email ?? '';
        _phoneController.text = data?['phone'] ?? '';
        isLoading = false; // 👈 مهم
      });
    }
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
          'Edit Profile',
          style: TextStyle(
            color: white,
            fontSize: 25.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(10.r),
            bottomRight: Radius.circular(10.r),
          ),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24.w, 174.h, 24.w, 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Username'),
            TextField(
              controller: _usernameController,
              focusNode: _usernameFocus,
              style: EditProfileScreen.fieldInputStyle,
              cursorColor: darkGreen,
              decoration: _fieldDecoration(icon: Icons.person_outline),
            ),
            SizedBox(height: 23.h),
            _label('Email'),
        TextField(
          controller: _emailController,
          readOnly: true,

              style: EditProfileScreen.fieldInputStyle,
              cursorColor: darkGreen,
              keyboardType: TextInputType.emailAddress,
              decoration: _fieldDecoration(icon: Icons.mail_outline),
            ),
            SizedBox(height: 23.h),
            _label('Phone Number'),
            TextField(
              controller: _phoneController,
              focusNode: _phoneFocus,
              style: EditProfileScreen.fieldInputStyle,
              cursorColor: darkGreen,
              keyboardType: TextInputType.phone,
              decoration: _fieldDecoration(icon: Icons.phone_outlined),
            ),
            SizedBox(height: 23.h),
            _label('Password'),
            TextField(
              controller: _passwordController,
              focusNode: _passwordFocus,
              style: EditProfileScreen.fieldInputStyle,
              cursorColor: darkGreen,
              obscureText: _obscurePassword,
              decoration: _fieldDecoration(
                icon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.remove_red_eye_outlined,
                    color: darkGreen,
                    size: 24.r,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),
            SizedBox(height: 47.h),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: EditProfileScreen.actionButtonsRowHorizontalInset.w,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final user = FirebaseAuth.instance.currentUser;

                        if (user != null) {
                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(user.uid)
                              .update({
                            'name': _usernameController.text.trim(),
                            'phone': _phoneController.text.trim(),
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Profile updated')),
                          );

                          Navigator.pop(context);
                        }
                      },
                      style: _profileActionButtonStyle(darkGreen),
                      child: const Text('SAVE'),
                    ),
                  ),
                  SizedBox(width: 45.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: _profileActionButtonStyle(gray1),
                      child: const Text('Cancel'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}
