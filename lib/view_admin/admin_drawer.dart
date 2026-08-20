import 'package:flutter/material.dart';

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: BACKEND - Lấy thông tin tài khoản Admin đang đăng nhập
    final adminUser = {"FullName": "Quản trị viên", "Email": "admin@hotel.com"};

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(
              adminUser['FullName'] ?? 'Admin',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            accountEmail: Text(adminUser['Email'] ?? ''),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                Icons.admin_panel_settings,
                size: 36,
                color: Colors.blue,
              ),
            ),
            decoration: const BoxDecoration(
              color: Colors.blueGrey,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard Overview'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/dashboard');
            },
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Quản lý Hạng phòng'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/room-types');
            },
          ),
          ListTile(
            leading: const Icon(Icons.meeting_room_outlined),
            title: const Text('Quản lý Danh sách Phòng'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/rooms');
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Quản lý Đặt phòng'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/bookings');
            },
          ),
          ListTile(
            leading: const Icon(Icons.manage_accounts),
            title: const Text('Quản lý Người dùng & Phân quyền'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/users');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
            onTap: () {
              // TODO: BACKEND - Xóa Token / Session Admin
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
          ),
        ],
      ),
    );
  }
}
