import 'package:flutter/material.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  List<Map<String, dynamic>> _myBookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMyBookings();
  }

  void _fetchMyBookings() async {
    setState(() => _isLoading = true);

    // TODO: BACKEND - Call API: GET /api/v1/customer/my-bookings
    await Future.delayed(const Duration(milliseconds: 300));

    setState(() {
      _myBookings = [
        {
          "BookingID": 101,
          "RoomNumber": "101",
          "CheckIn": "2026-08-20",
          "CheckOut": "2026-08-22",
          "TotalPrice": 1000000,
          "Status": "Confirmed",
        },
        {
          "BookingID": 102,
          "RoomNumber": "201",
          "CheckIn": "2026-09-01",
          "CheckOut": "2026-09-03",
          "TotalPrice": 2400000,
          "Status": "Pending",
        },
      ];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử đặt phòng'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, '/customer/rooms');
            }
          },
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _myBookings.isEmpty
          ? const Center(child: Text('Bạn chưa có đơn đặt phòng nào.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _myBookings.length,
              itemBuilder: (context, index) {
                final booking = _myBookings[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      'Mã đơn: #${booking['BookingID']} - Phòng ${booking['RoomNumber']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Ngày: ${booking['CheckIn']} đến ${booking['CheckOut']}\nTổng: ${booking['TotalPrice']} VNĐ',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    isThreeLine: true,
                    // Bắt sự kiện click để chuyền dữ liệu và redirect sang trang Chi tiết
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/customer/booking-confirmation',
                        arguments:
                            booking, // Truyền dữ liệu đơn hàng sang màn chi tiết
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
