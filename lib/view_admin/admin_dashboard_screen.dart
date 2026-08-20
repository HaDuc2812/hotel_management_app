import 'package:flutter/material.dart';
import 'package:hotel_manager/view_admin/admin_drawer.dart';
import '../../services/admin_service.dart';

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

    final result = await AdminService.getDashboardStats();

    if (!mounted) return;

    setState(() {
      if (result['success'] == true) {
        _stats = result['data'];
      } else {
        _stats = {
          "totalRooms": 0,
          "activeBookings": 0,
          "totalRevenue": 0,
          "totalCustomers": 0,
        };
      }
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
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.85,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildStatCard(
                        'Tổng phòng',
                        '${_stats['totalRooms'] ?? 0}',
                        Icons.meeting_room_outlined,
                        Colors.blue,
                      ),
                      _buildStatCard(
                        'Đơn đặt phòng',
                        '${_stats['activeBookings'] ?? 0}',
                        Icons.book_online_outlined,
                        Colors.orange,
                      ),
                      _buildStatCard(
                        'Doanh thu',
                        _formatCurrency(_stats['totalRevenue']),
                        Icons.payments_outlined,
                        Colors.green,
                      ),
                      _buildStatCard(
                        'Khách hàng',
                        '${_stats['totalCustomers'] ?? _stats['totalUsers'] ?? 0}',
                        Icons.people_outline,
                        Colors.purple,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Quản lý hệ thống',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: const Icon(Icons.category_outlined, color: Colors.blue),
                    title: const Text('Quản lý Hạng phòng (Room Types)'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => Navigator.pushNamed(context, '/admin/room-types'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.meeting_room_outlined, color: Colors.green),
                    title: const Text('Quản lý Danh sách Phòng'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => Navigator.pushNamed(context, '/admin/rooms'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.receipt_long, color: Colors.orange),
                    title: const Text('Quản lý Đặt phòng & Thanh toán'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () =>
                        Navigator.pushNamed(context, '/admin/bookings'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.manage_accounts, color: Colors.purple),
                    title: const Text('Quản lý Tài khoản & Phân quyền'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => Navigator.pushNamed(context, '/admin/users'),
                  ),
                ],
              ),
            ),
    );
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0₫';
    final num val =
        amount is num ? amount : (num.tryParse(amount.toString()) ?? 0);
    final formatted = val.toInt().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return '$formatted₫';
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
