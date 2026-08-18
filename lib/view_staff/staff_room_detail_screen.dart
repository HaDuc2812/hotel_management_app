import 'package:flutter/material.dart';

/// ============================================================================
/// BACKEND DEV NOTES:
///
/// 1. API Endpoint gợi ý:
///    GET /api/v1/staff/rooms/{roomNumber}/detail
///
/// 2. Cấu trúc Response JSON mong đợi từ Backend:
///    {
///      "number": "102",
///      "floor": 1,
///      "type": "DOUBLE",
///      "status": "OCCUPIED",             // AVAILABLE | OCCUPIED | CLEANING | MAINTENANCE
///      "pricePerNight": 500000,
///      "capacity": 2,                    // Số khách tối đa
///      "bedType": "1 Giường đôi (King)",
///      "amenities": ["Wifi", "Điều hòa", "Tủ lạnh", "TV", "Máy sấy", "Ban công"],
///      "note": "Khách yêu cầu thêm 1 gối ôm",
///      "bookingInfo": {                  // null nếu phòng trống
///        "bookingId": "BK-2026-0818",
///        "guestName": "Nguyễn Văn A",
///        "phone": "0912345678",
///        "idCard": "001203004005",
///        "checkIn": "2026-08-18 14:00",
///        "checkOut": "2026-08-20 12:00",
///        "totalPaid": 1000000
///      }
///    }
/// ============================================================================

class StaffRoomDetailScreen extends StatelessWidget {
  final Map<String, dynamic> roomData;

  const StaffRoomDetailScreen({super.key, required this.roomData});

  @override
  Widget build(BuildContext context) {
    // Ép kiểu dữ liệu an toàn & Mock data chi tiết nếu dữ liệu truyền vào chưa đủ
    final String number = roomData['number'] ?? 'N/A';
    final int floor = roomData['floor'] ?? 1;
    final String type = roomData['type'] ?? 'Đơn';
    final String status = roomData['status'] ?? 'AVAILABLE';

    final int pricePerNight =
        roomData['pricePerNight'] ?? _getDefaultPrice(type);
    final int capacity =
        roomData['capacity'] ??
        (type.contains('Đôi') || type.contains('VIP') ? 2 : 1);
    final String bedType =
        roomData['bedType'] ??
        (type.contains('Đôi') ? '1 Giường đôi (King)' : '1 Giường đơn');
    final List<String> amenities = roomData['amenities'] != null
        ? List<String>.from(roomData['amenities'])
        : [
            'Wifi miễn phí',
            'Điều hòa',
            'Tủ lạnh mini',
            'Smart TV',
            'Máy sấy tóc',
          ];

    final String? guestName = roomData['guest'];
    final String? phone = roomData['phone'];

    return Scaffold(
      appBar: AppBar(
        title: Text('Chi Tiết Phòng $number'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Thẻ tổng quan Phòng & Trạng thái
            _buildStatusHeader(number, floor, type, status),
            const SizedBox(height: 16),

            // 2. Thông tin cấu hình chi tiết phòng
            _buildSectionTitle('Thông tin chi tiết phòng'),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildDetailRow(
                      Icons.payments,
                      'Giá phòng / đêm:',
                      '${_formatCurrency(pricePerNight)} VNĐ',
                    ),
                    const Divider(),
                    _buildDetailRow(
                      Icons.people,
                      'Sức chứa tối đa:',
                      '$capacity người',
                    ),
                    const Divider(),
                    _buildDetailRow(Icons.bed, 'Loại giường:', bedType),
                    const Divider(),
                    _buildDetailRow(Icons.stairs, 'Vị trí:', 'Tầng $floor'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Danh sách tiện ích phòng
            _buildSectionTitle('Tiện ích phòng'),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: amenities.map((item) {
                    return Chip(
                      avatar: const Icon(
                        Icons.check_circle,
                        color: Colors.blue,
                        size: 18,
                      ),
                      label: Text(item, style: const TextStyle(fontSize: 13)),
                      backgroundColor: Colors.blue.shade50,
                      side: BorderSide.none,
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 4. Thông tin khách đang ở (nếu phòng OCCUPIED)
            if (status == 'OCCUPIED') ...[
              _buildSectionTitle('Thông tin lưu trú hiện tại'),
              Card(
                color: Colors.red.shade50,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Colors.red.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildDetailRow(
                        Icons.person,
                        'Tên khách hàng:',
                        guestName ?? 'N/A',
                      ),
                      const Divider(),
                      _buildDetailRow(
                        Icons.phone,
                        'Số điện thoại:',
                        phone ?? 'N/A',
                      ),
                      const Divider(),
                      _buildDetailRow(
                        Icons.login,
                        'Thời gian Check-in:',
                        '18/08/2026 - 14:00',
                      ),
                      const Divider(),
                      _buildDetailRow(
                        Icons.logout,
                        'Dự kiến Check-out:',
                        '20/08/2026 - 12:00',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ] else ...[
              const SizedBox(height: 24),
            ],

            // 5. Nút Thao tác động theo Trạng thái
            _buildActionButton(context, status, number),
          ],
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black45,
        ),
      ),
    );
  }

  Widget _buildStatusHeader(
    String number,
    int floor,
    String type,
    String status,
  ) {
    Color statusColor;
    String statusText;

    switch (status) {
      case 'OCCUPIED':
        statusColor = Colors.red.shade700;
        statusText = 'Đang có khách';
        break;
      case 'CLEANING':
        statusColor = Colors.orange.shade800;
        statusText = 'Đang dọn phòng';
        break;
      case 'MAINTENANCE':
        statusColor = Colors.grey.shade700;
        statusText = 'Đang bảo trì';
        break;
      case 'AVAILABLE':
      default:
        statusColor = Colors.green.shade700;
        statusText = 'Phòng trống';
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.08),
        border: Border.all(color: statusColor, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PHÒNG $number',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Hạng phòng: $type (Tầng $floor)',
                style: const TextStyle(color: Colors.black45, fontSize: 14),
              ),
            ],
          ),
          Chip(
            label: Text(
              statusText,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: statusColor,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blue.shade800),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(color: Colors.black45, fontSize: 14),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String status,
    String roomNumber,
  ) {
    if (status == 'OCCUPIED') {
      return SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.receipt_long),
          label: const Text(
            'TẠO HÓA ĐƠN & CHECK-OUT',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade700,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () {
            Navigator.pushNamed(
              context,
              '/staff/checkout-invoice',
              arguments: roomData,
            );
          },
        ),
      );
    } else if (status == 'AVAILABLE') {
      return SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.person_add),
          label: const Text(
            'TẠO ĐƠN WALKIN (TẠI CHỖ)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade700,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () {
            Navigator.pushNamed(
              context,
              '/staff/create-walkin',
              arguments: roomData,
            );
          },
        ),
      );
    } else {
      return SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.check_circle_outline),
          label: const Text(
            'XÁC NHẬN PHÒNG ĐÃ SẴN SÀNG',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade700,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Đã đổi trạng thái phòng $roomNumber thành Trống',
                ),
              ),
            );
          },
        ),
      );
    }
  }

  int _getDefaultPrice(String type) {
    if (type.contains('VIP')) return 800000;
    if (type.contains('Suite')) return 1200000;
    if (type.contains('Đôi')) return 500000;
    return 350000;
  }

  String _formatCurrency(int amount) {
    return amount.toString().replaceAllRegExp(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      '.',
    );
  }
}

extension RegExpExtension on String {
  String replaceAllRegExp(RegExp regex, String replacement) {
    return replaceAll(regex, replacement);
  }
}
