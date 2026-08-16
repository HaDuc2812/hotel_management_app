import 'package:flutter/material.dart';

class RoomDetailsScreen extends StatelessWidget {
  const RoomDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Read passed room data
    final room =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {
          "RoomID": 0,
          "RoomNumber": "101",
          "Price": 500000,
          "Status": "Available",
          "Description": "Mô tả mẫu...",
        };

    final isAvailable = room['Status'] == 'Available';

    return Scaffold(
      appBar: AppBar(title: Text('Phòng ${room['RoomNumber']}')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TODO: BACKEND - Load room image gallery / banner
                  Image.network(
                    'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=1200&q=80',
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Phòng ${room['RoomNumber']}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${room['Price']} VNĐ/đêm',
                              style: TextStyle(
                                fontSize: 18,
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Mô tả phòng',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          room['Description'] ?? 'Chưa có mô tả',
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isAvailable
                    ? () => Navigator.pushNamed(
                        context,
                        '/customer/booking-form',
                        arguments: room,
                      )
                    : null,
                child: Text(isAvailable ? 'Đặt phòng ngay' : 'Phòng đang bận'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
