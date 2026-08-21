import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class RoomDetailsScreen extends StatefulWidget {
  const RoomDetailsScreen({super.key});

  @override
  State<RoomDetailsScreen> createState() => _RoomDetailsScreenState();
}

class _RoomDetailsScreenState extends State<RoomDetailsScreen> {
  bool _isLoggedIn = false;
  bool _isCheckingAuth = true;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  void _checkAuthStatus() async {
    final loggedIn = await AuthService.isLoggedIn();
    if (mounted) {
      setState(() {
        _isLoggedIn = loggedIn;
        _isCheckingAuth = false;
      });
    }
  }

  void _handleBookingAction(BuildContext context, Map<String, dynamic> room) {
    if (!_isLoggedIn) {
      _showLoginRequiredDialog(context);
    } else {
      final status = (room['Status'] ?? room['status'] ?? 'AVAILABLE').toString().toUpperCase();
      if (status != 'AVAILABLE') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Phòng này hiện không còn trống. Vui lòng chọn phòng khác!'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      Navigator.pushNamed(
        context,
        '/customer/booking-form',
        arguments: room,
      );
    }
  }

  void _showLoginRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.lock_outline, color: Colors.blue),
            SizedBox(width: 8),
            Text('Yêu cầu đăng nhập', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Bạn cần đăng nhập tài khoản để kiểm tra tình trạng phòng trống thực tế và tiến hành đặt phòng.',
          style: TextStyle(height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Để sau', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, '/login');
            },
            child: const Text('Đăng nhập ngay', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getAmenitiesByRoomType(String? roomType, dynamic priceVal) {
    final type = (roomType ?? '').toLowerCase();
    final double price = (priceVal is num)
        ? priceVal.toDouble()
        : (double.tryParse(priceVal?.toString() ?? '') ?? 0.0);

    // Kích thước TV phân cấp theo độ đắt của phòng (to nhất là 85 inch)
    String tvLabel = 'Smart TV 50 inch';
    if (type.contains('duplex') || type.contains('tổng thống') || type.contains('penthouse') || price >= 5000000) {
      tvLabel = 'Smart TV 4K 85 inch';
    } else if (type.contains('vip') || type.contains('suite') || price >= 2500000) {
      tvLabel = 'Smart TV 4K 75 inch';
    } else if (type.contains('deluxe') || type.contains('cao cấp') || price >= 1000000) {
      tvLabel = 'Smart TV 4K 65 inch';
    }

    final List<Map<String, dynamic>> baseAmenities = [
      {'icon': Icons.wifi, 'label': 'Wifi tốc độ cao'},
      {'icon': Icons.ac_unit, 'label': 'Điều hòa 2 chiều'},
      {'icon': Icons.tv, 'label': tvLabel},
      {'icon': Icons.dry_cleaning, 'label': 'Máy sấy tóc'},
      {'icon': Icons.shower, 'label': 'Vòi sen nóng lạnh'},
    ];

    // Phòng hạng cao cấp / VIP / Duplex / Suite / Tổng thống hoặc giá từ 1.5 triệu trở lên
    if (type.contains('vip') ||
        type.contains('suite') ||
        type.contains('duplex') ||
        type.contains('tổng thống') ||
        type.contains('penthouse') ||
        type.contains('luxury') ||
        price >= 1500000) {
      return [
        ...baseAmenities,
        {'icon': Icons.local_bar, 'label': 'Tủ lạnh Minibar cao cấp'},
        {'icon': Icons.coffee_maker, 'label': 'Máy pha Cà phê Espresso'},
        {'icon': Icons.bathtub, 'label': 'Bồn tắm nằm massage'},
        {'icon': Icons.lock, 'label': 'Két sắt an toàn'},
        {'icon': Icons.balcony, 'label': 'Ban công view toàn cảnh'},
      ];
    } else if (type.contains('deluxe') || type.contains('đôi') || price >= 800000) {
      return [
        ...baseAmenities,
        {'icon': Icons.local_bar, 'label': 'Tủ lạnh Minibar'},
        {'icon': Icons.coffee_maker, 'label': 'Ấm siêu tốc & Trà miễn phí'},
        {'icon': Icons.balcony, 'label': 'Ban công thoáng mát'},
        {'icon': Icons.desk, 'label': 'Bàn làm việc'},
      ];
    }

    return [
      ...baseAmenities,
      {'icon': Icons.desk, 'label': 'Bàn làm việc'},
    ];
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0 ₫';
    final n = num.tryParse(amount.toString()) ?? 0;
    return '${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} ₫';
  }

  @override
  Widget build(BuildContext context) {
    final raw = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};

    // Chuẩn hóa dữ liệu phòng đa nguồn an toàn 100%
    final String roomNumber = (raw['RoomNumber'] ?? raw['roomNumber'] ?? '101').toString();
    final dynamic rt = raw['roomTypeId'];
    final String roomType = (raw['RoomType'] ??
            (rt is Map ? rt['typeName'] : null) ??
            raw['roomType'] ??
            'Tiêu chuẩn')
        .toString();

    final int floor = raw['Floor'] ??
        raw['floor'] ??
        (roomNumber.isNotEmpty ? int.tryParse(roomNumber[0]) ?? 1 : 1);

    final dynamic price = raw['Price'] ?? raw['price'] ?? (rt is Map ? rt['basePrice'] : 500000);
    final String status = (raw['Status'] ?? raw['status'] ?? 'AVAILABLE').toString().toUpperCase();
    final bool isAvailable = status == 'AVAILABLE';

    final String desc = (raw['Description'] ?? raw['description'] ?? (rt is Map ? rt['description'] : '')).toString();

    // Xử lý link ảnh an toàn
    final dynamic rawImg = raw['ImageUrl'] ??
        raw['imageUrl'] ??
        (raw['images'] is List && (raw['images'] as List).isNotEmpty ? raw['images'][0] : null) ??
        (rt is Map ? rt['imageUrl'] : null);

    final String imageUrl = (rawImg != null && rawImg.toString().trim().isNotEmpty)
        ? rawImg.toString().trim()
        : 'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=800&q=80';

    final mappedRoom = {
      ...raw,
      "_id": raw['_id'] ?? raw['RoomID'],
      "RoomID": raw['_id'] ?? raw['RoomID'],
      "RoomNumber": roomNumber,
      "RoomType": roomType,
      "Price": price,
      "Status": status,
      "Floor": floor,
      "Description": desc,
      "ImageUrl": imageUrl,
    };

    final amenities = _getAmenitiesByRoomType(roomType, price);

    return Scaffold(
      appBar: AppBar(
        title: Text('Phòng $roomNumber - $roomType'),
        actions: [
          IconButton(
            icon: Icon(_isLoggedIn ? Icons.bookmark_border : Icons.login),
            tooltip: _isLoggedIn ? 'Lưu phòng' : 'Đăng nhập',
            onPressed: () {
              if (!_isLoggedIn) {
                Navigator.pushNamed(context, '/login');
              }
            },
          ),
        ],
      ),
      body: _isCheckingAuth
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Ảnh phòng lớn với Fallback toàn màn hình
                        Stack(
                          children: [
                            Container(
                              height: 240,
                              width: double.infinity,
                              color: Colors.grey.shade200,
                              child: Image.network(
                                imageUrl,
                                height: 240,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  height: 240,
                                  width: double.infinity,
                                  color: Colors.blueGrey.shade100,
                                  alignment: Alignment.center,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.hotel, size: 50, color: Colors.blueGrey.shade400),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Ảnh phòng $roomType',
                                        style: TextStyle(
                                          color: Colors.blueGrey.shade700,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              left: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.black.withAlpha(180),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Phòng $roomNumber',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            // Badge Trạng thái: Chỉ hiển thị chi tiết khi đã đăng nhập hoặc tag VIP
                            if (_isLoggedIn)
                              Positioned(
                                top: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: isAvailable ? Colors.green : Colors.red.shade700,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    isAvailable ? '🟢 Sẵn sàng' : '🔴 Đã có khách',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              )
                            else if (roomType.toUpperCase().contains('VIP'))
                              Positioned(
                                top: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.shade700,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'VIP',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),

                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Hạng phòng & Giá
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          roomType,
                                          style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Tầng $floor • Không gian sang trọng, thoáng đãng',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        _formatCurrency(price),
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue.shade800,
                                        ),
                                      ),
                                      const Text(
                                        '/ đêm',
                                        style: TextStyle(color: Colors.grey, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              const Divider(),

                              // Mô tả
                              const Text(
                                'Mô tả phòng',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                desc.trim().isNotEmpty
                                    ? desc
                                    : 'Phòng được thiết kế theo phong cách hiện đại, tinh tế với đầy đủ trang thiết bị cao cấp, mang lại không gian thư giãn lý tưởng cho kỳ nghỉ của bạn.',
                                style: TextStyle(
                                  color: Colors.grey.shade800,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Divider(),

                              // Tiện nghi
                              const Text(
                                'Tiện nghi phòng',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: amenities.map((item) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.grey.shade300),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(item['icon'] as IconData, size: 18, color: Colors.blue.shade700),
                                        const SizedBox(width: 8),
                                        Text(
                                          item['label'] as String,
                                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Thanh nút Đặt phòng phía dưới
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(15),
                        blurRadius: 10,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Giá phòng', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            Text(
                              _formatCurrency(price),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          backgroundColor: !_isLoggedIn
                              ? Colors.blue.shade800
                              : (isAvailable ? Theme.of(context).primaryColor : Colors.grey),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: Icon(
                          !_isLoggedIn ? Icons.lock_outline : Icons.calendar_month,
                          color: Colors.white,
                        ),
                        label: Text(
                          !_isLoggedIn
                              ? 'Đăng nhập để đặt'
                              : (isAvailable ? 'Đặt phòng ngay' : 'Hết phòng'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        onPressed: () => _handleBookingAction(context, mappedRoom),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
