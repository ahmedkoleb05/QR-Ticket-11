import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/colors.dart';
import '../../widgets/admin_shared_widgets.dart';
import 'create_account_screen.dart';

class ManageAccountScreen extends StatefulWidget {
  const ManageAccountScreen({super.key});

  @override
  State<ManageAccountScreen> createState() => _ManageAccountScreenState();
}

class _ManageAccountScreenState extends State<ManageAccountScreen> {
  int _tab = 0;

  Future<void> _softDeleteUser(String uid) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update({
      'status': 'deleted',
      'deletedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCustomer = _tab == 0;
    final title =
    isCustomer ? 'Manage Customer Account' : 'Manage Employee Account';

    return Scaffold(
      backgroundColor: white,
      appBar: adminGreenAppBar(title, context),
      body: Column(
        children: [
          SizedBox(height: 14.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ToggleBtn(
                label: 'Customer',
                active: _tab == 0,
                onTap: () => setState(() => _tab = 0),
              ),
              SizedBox(width: 10.w),
              _ToggleBtn(
                label: 'Employee',
                active: _tab == 1,
                onTap: () => setState(() => _tab = 1),
              ),
            ],
          ),

          SizedBox(height: 14.h),

          Expanded(
            child: isCustomer
                ? _buildCustomerList()
                : _buildEmployeeList(),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 20.h),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateAccountScreen(),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen,
                  foregroundColor: white,
                  padding: EdgeInsets.symmetric(vertical: 15.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerList() => StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'customer')
        .snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }

      final users = snapshot.data!.docs.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return data['status'] != 'deleted';
      }).toList();

      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: users.length,
        itemBuilder: (_, i) {
          final user = users[i];
          final data = user.data() as Map<String, dynamic>;

          final name = data['name'] ?? '';
          final email = data['email'] ?? '';
          final isBlocked = data['status'] == 'blocked';

          return Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15.sp,
                          ),
                        ),
                        Text(
                          email,
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding:
                      const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isBlocked
                            ? const Color(0xFFFFEBEE)
                            : const Color(0xFFD4EDDA),
                        borderRadius:
                        BorderRadius.circular(8),
                      ),
                      child: Text(
                        isBlocked ? 'Blocked' : 'Active',
                        style: TextStyle(
                          color: isBlocked
                              ? Colors.red
                              : darkGreen,
                          fontSize: 12.sp,
                          fontWeight:
                          FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    _actionBtn(
                      isBlocked ? 'Unblock' : 'Block',
                      isBlocked
                          ? const Color(0xFFD4EDDA)
                          : const Color(0xFFFFCDD2),
                      isBlocked
                          ? darkGreen
                          : Colors.red,
                          () async {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.id)
                            .update({
                          'status': isBlocked
                              ? 'active'
                              : 'blocked',
                        });
                      },
                    ),
                    SizedBox(width: 10.w),
                    _actionBtn(
                      'Remove',
                      Colors.grey.shade200,
                      Colors.grey.shade700,
                          () => _softDeleteUser(user.id),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );

  Widget _buildEmployeeList() => StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'employee')
        .snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }

      final users = snapshot.data!.docs.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return data['status'] != 'deleted';
      }).toList();

      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: users.length,
        itemBuilder: (_, i) {
          final user = users[i];
          final data = user.data() as Map<String, dynamic>;

          final name = data['name'] ?? '';
          final email = data['email'] ?? '';

          return Container(
            margin: EdgeInsets.only(bottom: 10.h),
            padding: EdgeInsets.symmetric(
              horizontal: 14.w,
              vertical: 12.h,
            ),
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.grey.shade300,
              ),
              borderRadius:
              BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15.sp,
                        ),
                      ),
                      Text(
                        email,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 24.r,
                  ),
                  onPressed: () => _softDeleteUser(user.id),
                ),
              ],
            ),
          );
        },
      );
    },
  );

  Widget _actionBtn(
      String label,
      Color bg,
      Color fg,
      VoidCallback onTap,
      ) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 6.h,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
}

class _ToggleBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ToggleBtn({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.symmetric(
        horizontal: 20.w,
        vertical: 8.h,
      ),
      decoration: BoxDecoration(
        color: active
            ? darkGreen
            : Colors.grey.shade300,
        borderRadius:
        BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active
              ? white
              : Colors.grey.shade700,
          fontWeight: FontWeight.w600,
          fontSize: 13.sp,
        ),
      ),
    ),
  );
}