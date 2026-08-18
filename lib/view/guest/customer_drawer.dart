import 'package:flutter/material.dart';

class CustomerDrawer extends StatelessWidget {
  const CustomerDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: BACKEND - Lấy thông tin User đăng nhập hiện tại từ SharedPreferences / Auth Provider
    final user = {
      "FullName": "Nguyễn Văn Khách",
      "Email": "customer@gmail.com",
    };

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(
              user['FullName'] ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            accountEmail: Text(user['Email'] ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                (user['FullName'] ?? 'U')[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            decoration: BoxDecoration(color: Theme.of(context).primaryColor),
          ),
          ListTile(
            leading: const Icon(Icons.meeting_room),
            title: const Text('Danh sách & Đặt phòng'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/customer/rooms');
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Lịch sử đặt phòng'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/customer/my-bookings');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
            onTap: () {
              // TODO: BACKEND - Xóa Auth Token / Session
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
          ),
        ],
      ),
    );
  }
}
