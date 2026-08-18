import 'package:flutter/material.dart';

class RoomDetailsScreen extends StatelessWidget {
  const RoomDetailsScreen({super.key});

  // 1. Khai báo danh sách tiện nghi theo từng loại phòng
  List<Map<String, dynamic>> _getAmenitiesByRoomType(String? roomType) {
    // Các tiện nghi cơ bản (Phòng nào cũng có)
    final List<Map<String, dynamic>> baseAmenities = [
      {'icon': Icons.wifi, 'label': 'Wifi tốc độ cao'},
      {'icon': Icons.ac_unit, 'label': 'Điều hòa 2 chiều'},
      {'icon': Icons.tv, 'label': 'Smart TV'},
      {'icon': Icons.dry_cleaning, 'label': 'Máy sấy tóc'},
      {'icon': Icons.shower, 'label': 'Vòi sen nóng lạnh'},
    ];

    switch (roomType) {
      case 'Deluxe Double':
        return [
          ...baseAmenities,
          {'icon': Icons.local_bar, 'label': 'Tủ lạnh Minibar'},
          {'icon': Icons.coffee_maker, 'label': 'Ấm siêu tốc & Trà/Cà phê'},
          {'icon': Icons.balcony, 'label': 'Ban công thoáng mát'},
        ];

      case 'VIP Suite':
        return [
          ...baseAmenities,
          {'icon': Icons.local_bar, 'label': 'Tủ lạnh Minibar'},
          {'icon': Icons.coffee_maker, 'label': 'Máy pha Cà phê Espresso'},
          {'icon': Icons.bathtub, 'label': 'Bồn tắm nằm massage'},
          {'icon': Icons.lock, 'label': 'Két sắt an toàn'},
          {'icon': Icons.balcony, 'label': 'Ban công hướng thành phố'},
          {'icon': Icons.wine_bar, 'label': 'Rượu vang chào mừng'},
        ];

      case 'Family Suite':
        return [
          ...baseAmenities,
          {'icon': Icons.kitchen, 'label': 'Tủ lạnh lớn & Bếp mini'},
          {'icon': Icons.chair, 'label': 'Bộ bàn ghế Sofa phòng khách'},
          {'icon': Icons.king_bed, 'label': '2 Giường lớn'},
          {'icon': Icons.lock, 'label': 'Két sắt an toàn'},
        ];

      case 'Standard Single':
      default:
        return [
          ...baseAmenities,
          {'icon': Icons.desk, 'label': 'Bàn làm việc nhỏ'},
        ];
    }
  }

  // 2. Khai báo thông số diện tích & giường theo từng loại phòng
  Map<String, String> _getRoomSpecs(String? roomType) {
    switch (roomType) {
      case 'Deluxe Double':
        return {
          'area': '35 m²',
          'capacity': 'Tối đa 2 người',
          'bed': '1 Giường King',
        };
      case 'VIP Suite':
        return {
          'area': '55 m²',
          'capacity': 'Tối đa 2 người',
          'bed': '1 Giường Super King',
        };
      case 'Family Suite':
        return {
          'area': '65 m²',
          'capacity': 'Tối đa 4 người',
          'bed': '2 Giường Queen',
        };
      case 'Standard Single':
      default:
        return {
          'area': '22 m²',
          'capacity': 'Tối đa 1 người',
          'bed': '1 Giường Đơn',
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    // Read passed room data
    final room =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {
          "RoomID": 0,
          "RoomNumber": "101",
          "RoomType": "Standard Single",
          "Price": 500000,
          "Status": "Available",
          "Description": "Mô tả mẫu...",
        };

    final isAvailable = room['Status'] == 'Available';
    final String roomType = room['RoomType'] ?? 'Standard Single';

    // Lấy tiện nghi và thông số tương ứng với loại phòng hiện tại
    final amenities = _getAmenitiesByRoomType(roomType);
    final specs = _getRoomSpecs(roomType);

    return Scaffold(
      appBar: AppBar(title: Text('Phòng ${room['RoomNumber']}')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner Ảnh phòng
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
                        // Tên phòng & Giá
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Phòng ${room['RoomNumber']}',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    roomType,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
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

                        // Thông số nhanh động theo loại phòng
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _QuickSpecItem(
                                icon: Icons.square_foot,
                                label: specs['area']!,
                              ),
                              _QuickSpecItem(
                                icon: Icons.person,
                                label: specs['capacity']!,
                              ),
                              _QuickSpecItem(
                                icon: Icons.king_bed,
                                label: specs['bed']!,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Mô tả phòng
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
                          style: const TextStyle(
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                        const Divider(height: 32),

                        // Danh sách Tiện nghi động theo từng loại phòng
                        Text(
                          'Tiện nghi phòng $roomType',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 10,
                          children: amenities.map((item) {
                            return SizedBox(
                              width:
                                  (MediaQuery.of(context).size.width - 48) / 2,
                              child: Row(
                                children: [
                                  Icon(
                                    item['icon'] as IconData,
                                    size: 20,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      item['label'] as String,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        const Divider(height: 32),

                        // Quy định & Chính sách
                        const Text(
                          'Quy định & Chính sách',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const _PolicyItem(
                          title: 'Thời gian nhận phòng',
                          value: 'Từ 14:00',
                        ),
                        const _PolicyItem(
                          title: 'Thời gian trả phòng',
                          value: 'Trước 12:00',
                        ),
                        const _PolicyItem(
                          title: 'Chính sách hủy',
                          value: 'Miễn phí hủy trước 24h',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Nút Đặt phòng
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(15),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: isAvailable
                    ? () => Navigator.pushNamed(
                        context,
                        '/customer/booking-form',
                        arguments: room,
                      )
                    : null,
                child: Text(
                  isAvailable ? 'Đặt phòng ngay' : 'Phòng đang bận',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickSpecItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _QuickSpecItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade700),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
        ),
      ],
    );
  }
}

class _PolicyItem extends StatelessWidget {
  final String title;
  final String value;

  const _PolicyItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
