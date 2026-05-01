import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/constants/colors.dart';
import '../../core/router/app_router.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    returnImage: false,
  );

  bool _isScanning = true;
  bool _isLoading = false;

  static const int qrWindowSeconds = 10;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (!_isScanning || !mounted) return;

    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final raw = barcodes.first.rawValue ?? "";

    setState(() {
      _isScanning = false;
      _isLoading = true;
    });

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! Map ||
          !decoded.containsKey('ticketId') ||
          !decoded.containsKey('window')) {
        await _fail("Invalid QR Format");
        return;
      }

      final String ticketId = decoded['ticketId'];
      final int scannedWindow = decoded['window'];

      final int currentWindow =
          DateTime.now().millisecondsSinceEpoch ~/
              (qrWindowSeconds * 1000);

      /// السماح بفارق Window واحدة فقط
      if ((currentWindow - scannedWindow).abs() > 1) {
        await _fail("QR Expired");
        return;
      }

      final doc = await FirebaseFirestore.instance
          .collection('payment_requests')
          .doc(ticketId)
          .get();

      if (!doc.exists) {
        await _fail("Ticket Not Found");
        return;
      }

      final ticket = doc.data()!;

      if (ticket['status'] != 'accepted') {
        await _fail("Ticket Not Approved");
        return;
      }

      if (ticket['isUsed'] == true) {
        await _fail("Ticket Already Used");
        return;
      }

      await doc.reference.update({
        'isUsed': true,
        'usedAt': FieldValue.serverTimestamp(),
        'scannedBy': FirebaseAuth.instance.currentUser?.uid,
      });

      await FirebaseFirestore.instance.collection('scan_logs').add({
        'ticketId': ticketId,
        'status': 'success',
        'reason': null,
        'createdAt': FieldValue.serverTimestamp(),
        'scannedBy': FirebaseAuth.instance.currentUser?.uid,
      });

      _goSuccess(ticketId);
    } catch (e) {
      await _fail("Corrupted QR");
    }
  }

  Future<void> _fail(String reason) async {
    await FirebaseFirestore.instance.collection('scan_logs').add({
      'status': 'failed',
      'reason': reason,
      'createdAt': FieldValue.serverTimestamp(),
      'scannedBy': FirebaseAuth.instance.currentUser?.uid,
    });

    _goFailure(reason);
  }

  void _goSuccess(String ticketId) {
    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      AppRoutes.staffSuccess,
      arguments: ticketId,
    );
  }

  void _goFailure(String reason) {
    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      AppRoutes.staffFailure,
      arguments: reason,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scanRect = Rect.fromCenter(
      center: Offset(
        MediaQuery.of(context).size.width / 2,
        MediaQuery.of(context).size.height / 2,
      ),
      width: 300.w,
      height: 300.w,
    );

    return Scaffold(
      backgroundColor: black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: white, size: 22.r),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            scanWindow: scanRect,
            onDetect: _onDetect,
          ),

          ColorFiltered(
            colorFilter: ColorFilter.mode(
              black.withValues(alpha: 0.7),
              BlendMode.srcOut,
            ),
            child: Stack(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    backgroundBlendMode: BlendMode.dstOut,
                  ),
                ),
                Center(
                  child: Container(
                    width: 260.w,
                    height: 260.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            top: 120.h,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'Scan QR Code',
                style: TextStyle(
                  color: white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          Center(
            child: SizedBox(
              width: 260.w,
              height: 260.w,
              child: Stack(
                children: [
                  const ScannerCorners(),
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (_, __) {
                      return Positioned(
                        top: _animationController.value * 260.w,
                        left: 10.w,
                        right: 10.w,
                        child: Container(
                          height: 2.h,
                          color: Colors.greenAccent,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 80.h,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: () => _scannerController.toggleTorch(),
                child: Container(
                  width: 64.w,
                  height: 64.w,
                  decoration: BoxDecoration(
                    color: white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.flashlight_on,
                    color: white,
                  ),
                ),
              ),
            ),
          ),

          if (_isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: CircularProgressIndicator(
                  color: Colors.greenAccent,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ScannerCorners extends StatelessWidget {
  const ScannerCorners({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ScannerCornersPainter(),
      child: Container(),
    );
  }
}

class _ScannerCornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    const corner = 30.0;

    canvas.drawPath(
      Path()
        ..moveTo(0, corner)
        ..lineTo(0, 0)
        ..lineTo(corner, 0),
      paint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(size.width - corner, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, corner),
      paint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - corner)
        ..lineTo(0, size.height)
        ..lineTo(corner, size.height),
      paint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(size.width - corner, size.height)
        ..lineTo(size.width, size.height)
        ..lineTo(size.width, size.height - corner),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}