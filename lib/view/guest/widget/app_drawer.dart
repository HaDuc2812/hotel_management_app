import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  final String role; // 'GUEST', 'CUSTOMER', 'ADMIN'
  final String userName;
  final String userEmail;

  const AppDrawer({
    super.key,
    required this.role,
    this.userName = 'Khách hàng',
    this.userEmail = 'guest@hotel.com',
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header chung cho Drawer
          UserAccountsDrawerHeader(
            accountName: Text(role == 'GUEST' ? 'Xin chào Khách' : userName),
            accountEmail: Text(
              role == 'GUEST' ? 'Đăng nhập để nhận ưu đãi' : userEmail,
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                role == 'ADMIN' ? Icons.admin_panel_settings : Icons.person,
                size: 36,
                color: Theme.of(context).primaryColor,
              ),
            ),
            decoration: BoxDecoration(color: Theme.of(context).primaryColor),
          ),

          // Menu dành cho GUEST (Chưa đăng nhập)
          if (role == 'GUEST') ...[
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Đăng nhập'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/login');
              },
            ),
            ListTile(
              leading: const Icon(Icons.search),
              title: const Text('Tìm phòng'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/search');
              },
            ),
          ],

          // Menu dành riêng cho CUSTOMER (Đã đăng nhập)
          if (role == 'CUSTOMER') ...[
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Trang chủ'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/home');
              },
            ),
            ListTile(
              leading: const Icon(Icons.bookmark_border),
              title: const Text('Phòng tôi đã đặt'),
              onTap: () {
                Navigator.pop(context);
                // TODO: BACKEND - GET /api/v1/customer/my-bookings
                Navigator.pushNamed(context, '/customer/my-bookings');
              },
            ),
            ListTile(
              leading: const Icon(Icons.search),
              title: const Text('Tìm phòng mới'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/search');
              },
            ),
          ],

          // Menu dành riêng cho ADMIN / STAFF
          if (role == 'ADMIN') ...[
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Admin Dashboard'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/admin/dashboard');
              },
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Quản lý Khách hàng (Guests List)'),
              onTap: () {
                Navigator.pop(context);
                // TODO: BACKEND - GET /api/v1/admin/guests
                Navigator.pushNamed(context, '/admin/guests');
              },
            ),
            ListTile(
              leading: const Icon(Icons.meeting_room),
              title: const Text('Quản lý Phòng (Rooms List)'),
              onTap: () {
                Navigator.pop(context);
                // TODO: BACKEND - GET /api/v1/admin/rooms
                Navigator.pushNamed(context, '/admin/rooms');
              },
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text('Quản lý Đặt phòng (Bookings List)'),
              onTap: () {
                Navigator.pop(context);
                // TODO: BACKEND - GET /api/v1/admin/bookings
                Navigator.pushNamed(context, '/admin/bookings');
              },
            ),
          ],

          // Nút Đăng xuất chung cho Customer & Admin
          if (role != 'GUEST') ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Đăng xuất',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                // TODO: BACKEND - Clear JWT token / session
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/home');
              },
            ),
          ],
        ],
      ),
    );
  }
}
