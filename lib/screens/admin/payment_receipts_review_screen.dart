import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class PaymentReceiptsReviewScreen extends StatefulWidget {
  const PaymentReceiptsReviewScreen({super.key});

  @override
  State<PaymentReceiptsReviewScreen> createState() =>
      _PaymentReceiptsReviewScreenState();
}

class _PaymentReceiptsReviewScreenState
    extends State<PaymentReceiptsReviewScreen> {
  int _lastCount = 0;
  final AudioPlayer _player = AudioPlayer();

  Future<void> _notifyNewPayment() async {
    await _player.play(AssetSource('sounds/notification.mp3'));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('New payment request received'),
        backgroundColor: darkGreen,
      ),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: white,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.chevron_left, color: white, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Payment Receipts Review',
          style: TextStyle(
            color: white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('payment_requests')
            .where('status', isEqualTo: 'pending')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          /// تنبيه عند زيادة العدد
          if (_lastCount != 0 && docs.length > _lastCount) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _notifyNewPayment();
            });
          }

          _lastCount = docs.length;

          if (docs.isEmpty) {
            return const Center(
              child: Text('No pending reviews'),
            );
          }

          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Column(
                  children: [
                    Text(
                      'Review Customer Requests',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'and approve bank transfers',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final doc = docs[i];
                    final data = doc.data() as Map<String, dynamic>;
                    final docId = doc.id;

                    return _ReceiptCard(
                      name: data['name'] ?? '',
                      email: data['email'] ?? '',
                      base64Img: data['imageBase64'],
                      status: data['status'],
                      onAccept: () async {
                        await FirebaseFirestore.instance
                            .collection('payment_requests')
                            .doc(docId)
                            .update({'status': 'accepted'});
                      },
                      onReject: () async {
                        await FirebaseFirestore.instance
                            .collection('payment_requests')
                            .doc(docId)
                            .update({'status': 'rejected'});
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  final String name;
  final String email;
  final String? base64Img;
  final String status;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _ReceiptCard({
    required this.name,
    required this.email,
    required this.base64Img,
    required this.status,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold)),
                    Text(email,
                        style: const TextStyle(color: Colors.grey)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCEEFF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    style: const TextStyle(
                      color: Color(0xFF1565C0),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                height: 250,
                color: const Color(0xFF2A2A2A),
                child: base64Img != null
                    ? Image.memory(
                  base64Decode(base64Img!),
                  fit: BoxFit.cover,
                )
                    : const Center(child: Text("No Image")),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onReject,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFCDD2),
                      foregroundColor: Colors.red,
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkGreen,
                      foregroundColor: white,
                    ),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}