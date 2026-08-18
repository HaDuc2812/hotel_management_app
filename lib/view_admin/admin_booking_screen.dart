import 'package:flutter/material.dart';
import 'package:hotel_manager/view_admin/admin_drawer.dart';


class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  List<Map<String, dynamic>> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  void _fetchBookings() async {
    setState(() => _isLoading = true);

    // TODO: BACKEND - Call API: GET /api/v1/admin/bookings
    await Future.delayed(const Duration(milliseconds: 300));

    setState(() {
      _bookings = [
        {
          "BookingID": 101,
          "CustomerName": "Nguyễn Văn A",
          "CustomerEmail": "customer@gmail.com",
          "CustomerPhone": "0987654321",
          "RoomNumber": "101",
          "CheckIn": "2026-08-20",
          "CheckOut": "2026-08-22",
          "TotalPrice": 1000000,
          "Status": "Pending",
        },
        {
          "BookingID": 102,
          "CustomerName": "Trần Thị B",
          "CustomerEmail": "tranthib@gmail.com",
          "CustomerPhone": "0912345678",
          "RoomNumber": "201",
          "CheckIn": "2026-09-01",
          "CheckOut": "2026-09-03",
          "TotalPrice": 2400000,
          "Status": "Confirmed",
        },
      ];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý đặt phòng')),
      drawer: const AdminDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _bookings.length,
              itemBuilder: (context, index) {
                final booking = _bookings[index];
                return Card(
                  child: ListTile(
                    title: Text(
                      'Đơn #${booking['BookingID']} - Phòng ${booking['RoomNumber']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Khách: ${booking['CustomerName']}\nNgày: ${booking['CheckIn']} -> ${booking['CheckOut']}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    isThreeLine: true,
                    onTap: () async {
                      // Chuyển sang màn hình Chi tiết đơn đặt phòng
                      final isUpdated = await Navigator.pushNamed(
                        context,
                        '/admin/bookings/detail',
                        arguments: booking, // Truyền Map data sang
                      );

                      if (isUpdated == true) {
                        _fetchBookings(); // Reload lại danh sách sau khi cập nhật
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}
