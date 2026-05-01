import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/colors.dart';
import '../../core/router/app_router.dart';
import '../../widgets/bottom_nav.dart';

class UploadPaymentScreenshotScreen extends StatefulWidget {
  const UploadPaymentScreenshotScreen({super.key});

  @override
  State<UploadPaymentScreenshotScreen> createState() =>
      _UploadPaymentScreenshotScreenState();
}

class _UploadPaymentScreenshotScreenState
    extends State<UploadPaymentScreenshotScreen> {
  static const int _maxBytes = 5 * 1024 * 1024;

  final ImagePicker _picker = ImagePicker();

  String? _fileName;
  Uint8List? _imageBytes;

  bool _rejectionShown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_rejectionShown) return;

    final rawArgs = ModalRoute.of(context)?.settings.arguments;

    if (rawArgs is Map<String, dynamic> &&
        rawArgs['status'] == 'rejected') {
      _rejectionShown = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment rejected ❌'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      });
    }
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('المعرض'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('الكاميرا'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source == null || !mounted) return;

    try {
      final x = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        imageQuality: 88,
      );

      if (x == null || !mounted) return;

      final bytes = await x.readAsBytes();

      if (bytes.length > _maxBytes) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('الصورة أكبر من 5 ميجابايت'),
            backgroundColor: darkGreen,
          ),
        );
        return;
      }

      setState(() {
        _imageBytes = bytes;
        _fileName = x.name;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر اختيار الصورة: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final rawArgs = ModalRoute.of(context)?.settings.arguments;
    final args =
    rawArgs is Map<String, dynamic> ? rawArgs : null;

    return Scaffold(
      backgroundColor: white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 12.h),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 43.w,
                  height: 43.w,
                  decoration: const BoxDecoration(
                    color: darkGreen,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.chevron_left, color: white, size: 26.r),
                ),
              ),
              SizedBox(height: 16.h),
              Center(
                child: Text(
                  'Upload Payment Screenshot',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: black,
                  ),
                ),
              ),
              const Spacer(),
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Container(
                      width: 300.w,
                      height: 200.h,
                      color: Colors.grey.shade300,
                      child: _imageBytes == null
                          ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_outlined,
                              size: 52.r,
                              color: Colors.grey.shade700),
                          SizedBox(height: 8.h),
                          Text(
                            'Tap to upload screenshot',
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 5.h),
                          Text(
                            'PNG, JPEG, up to 5MB',
                            style: TextStyle(fontSize: 16.sp),
                          ),
                        ],
                      )
                          : Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.memory(_imageBytes!,
                              fit: BoxFit.cover),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              color: Colors.black54,
                              padding: EdgeInsets.all(6.h),
                              child: Text(
                                _fileName ?? '',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: white, fontSize: 13.sp),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              Center(
                child: SizedBox(
                  width: 130.w,
                  height: 48.h,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (_imageBytes == null) {
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Upload screenshot first'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      final user = FirebaseAuth.instance.currentUser;
                      if (user == null) return;

                      final existing = await FirebaseFirestore.instance
                          .collection('payment_requests')
                          .where('userId', isEqualTo: user.uid)
                          .where('status', isEqualTo: 'pending')
                          .get();

                      if (existing.docs.isNotEmpty) {
                        Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.paymentUnderReview,
                          arguments: {
                            'ticketId': existing.docs.first.id,
                          },
                        );
                        return;
                      }

                      try {
                        final base64Image = base64Encode(_imageBytes!);

                        final doc = FirebaseFirestore.instance
                            .collection('payment_requests')
                            .doc();

                        await doc.set({
                          'ticketId': doc.id,
                          'userId': user.uid,
                          'name': user.displayName ??
                              user.email?.split('@')[0] ??
                              'User',
                          'email': user.email ?? '',
                          'match': args?['match'] ?? {},
                          'category': args?['category'] ?? 'Unknown',
                          'amount': args?['amount'] ?? '',
                          'imageBase64': base64Image,
                          'status': 'pending',
                          'createdAt': FieldValue.serverTimestamp(),
                        });

                        Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.paymentUnderReview,
                          arguments: {
                            'ticketId': doc.id,
                          },
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkGreen,
                      foregroundColor: white,
                    ),
                    child: Text(
                      'Submit',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}