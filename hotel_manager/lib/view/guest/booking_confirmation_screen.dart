import 'package:flutter/material.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Nhận dữ liệu truyền từ màn hình My Bookings hoặc Payment
    final booking =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {
          "BookingID": 101,
          "RoomNumber": "101",
          "CheckIn": "2026-08-20",
          "CheckOut": "2026-08-22",
          "TotalPrice": 1000000,
          "Status": "Confirmed",
        };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết đặt phòng'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              Navigator.pop(context), // Mũi tên quay lại trang trước
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mã đặt phòng: #${booking['BookingID']}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 24),
                    Text('Số phòng: ${booking['RoomNumber']}'),
                    const SizedBox(height: 8),
                    Text('Ngày nhận phòng: ${booking['CheckIn']}'),
                    const SizedBox(height: 8),
                    Text('Ngày trả phòng: ${booking['CheckOut']}'),
                    const SizedBox(height: 8),
                    Text(
                      'Trạng thái: ${booking['Status']}',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tổng thanh toán: ${booking['TotalPrice']} VNĐ',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Về thẳng trang danh sách phòng
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/customer/rooms',
                    (route) => false,
                  );
                },
                child: const Text('Về trang danh sách phòng'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
