import 'package:flutter/material.dart';
import 'package:hotel_manager/view_admin/admin_drawer.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDashboardStats();
  }

  void _fetchDashboardStats() async {
    setState(() => _isLoading = true);

    // TODO: BACKEND - Call API: GET /api/v1/admin/dashboard-stats
    // Expected response format:
    // {
    //   "totalRooms": 20,
    //   "activeBookings": 8,
    //   "totalRevenue": 15000000,
    //   "totalUsers": 45
    // }

    await Future.delayed(const Duration(milliseconds: 300));
    setState(() {
      _stats = {
        "totalRooms": 20,
        "activeBookings": 8,
        "totalRevenue": 15000000,
        "totalUsers": 45,
      };
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      drawer: AdminDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => _fetchDashboardStats(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildStatCard(
                        'Tổng phòng',
                        '${_stats['totalRooms']}',
                        Icons.meeting_room,
                        Colors.blue,
                      ),
                      _buildStatCard(
                        'Đơn đặt phòng',
                        '${_stats['activeBookings']}',
                        Icons.book_online,
                        Colors.orange,
                      ),
                      _buildStatCard(
                        'Doanh thu',
                        '${_stats['totalRevenue']}đ',
                        Icons.attach_money,
                        Colors.green,
                      ),
                      _buildStatCard(
                        'Khách hàng',
                        '${_stats['totalUsers']}',
                        Icons.people,
                        Colors.purple,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Quản lý hệ thống',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: const Icon(Icons.king_bed),
                    title: const Text('Quản lý Phòng & Loại phòng'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => Navigator.pushNamed(context, '/admin/rooms'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.receipt_long),
                    title: const Text('Quản lý Đặt phòng & Thanh toán'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () =>
                        Navigator.pushNamed(context, '/admin/bookings'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.manage_accounts),
                    title: const Text('Quản lý Tài khoản & Phân quyền'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => Navigator.pushNamed(context, '/admin/users'),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              title,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
