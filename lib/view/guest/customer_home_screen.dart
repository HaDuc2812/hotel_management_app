import 'package:flutter/material.dart';
import 'package:hotel_manager/view/guest/my_booking_screen.dart';


/*
================================================================================
TODO: BACKEND INTEGRATION - CUSTOMER HOME PAGE API
================================================================================
1. API GET THÔNG TIN DASHBOARD KHÁCH HÀNG:
   GET /api/v1/customer/home-dashboard
   Headers: { "Authorization": "Bearer <CUSTOMER_JWT_TOKEN>" }

2. Response JSON Payload mong đợi (HTTP 200 OK):
   {
     "statusCode": 200,
     "data": {
       "user": {
         "name": "Nguyễn Văn An",
         "avatarUrl": null
       },
       "activeBooking": {              // null nếu khách hiện không ở phòng nào
         "bookingId": 101,
         "roomNumber": "101",
         "roomType": "Phòng Đôi VIP",
         "checkIn": "2026-08-18",
         "checkOut": "2026-08-20",
         "status": "IN_HOUSE"          // Enum: IN_HOUSE | CHECKOUT_REQ
       },
       "featuredRooms": [              // Danh sách phòng gợi ý đặt thêm
         {
           "roomId": 201,
           "roomNumber": "201",
           "type": "Suite VIP",
           "pricePerNight": 1200000,
           "imageUrl": "https://via.placeholder.com/150"
         }
       ]
     }
   }
================================================================================
*/

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  bool _isLoading = true;

  // Mock data thông tin người dùng & đơn đặt phòng đang hoạt động từ DB
  Map<String, dynamic>? _activeBooking = {
    "BookingID": 101,
    "RoomNumber": "101",
    "RoomType": "Phòng Đôi VIP",
    "CheckIn": "2026-08-18",
    "CheckOut": "2026-08-20",
    "TotalPrice": 1000000,
    "Status": "IN_HOUSE", // 'IN_HOUSE' hoặc 'CHECKOUT_REQ'
  };

  final List<Map<String, dynamic>> _featuredRooms = [
    {
      "RoomNumber": "201",
      "Type": "Suite Tổng Thống",
      "Price": 2500000,
      "Rating": 4.9,
    },
    {
      "RoomNumber": "305",
      "Type": "Phòng VIP Hướng Biển",
      "Price": 1500000,
      "Rating": 4.8,
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  void _fetchDashboardData() async {
    // TODO [BACKEND]: Gọi API GET /api/v1/customer/home-dashboard
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: const [
            CircleAvatar(
              backgroundColor: Colors.white24,
              child: Icon(Icons.person, color: Colors.white),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xin chào,',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
                Text(
                  'Nguyễn Văn An',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => _fetchDashboardData(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // BANNER PHÒNG ĐANG Ở (NẾU CÓ ACTIVE BOOKING)
                    if (_activeBooking != null) ...[
                      const Text(
                        'Phòng bạn đang lưu trú',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildActiveBookingCard(_activeBooking!),
                      const SizedBox(height: 24),
                    ],

                    // THANH LỐI TẮC DỊCH VỤ KHÁCH SẠN
                    const Text(
                      'Dịch vụ tiện ích',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildServiceItem(
                          Icons.restaurant,
                          'Gọi món',
                          Colors.orange,
                        ),
                        _buildServiceItem(
                          Icons.cleaning_services,
                          'Dọn phòng',
                          Colors.blue,
                        ),
                        _buildServiceItem(
                          Icons.local_laundry_service,
                          'Giặt ủi',
                          Colors.purple,
                        ),
                        _buildServiceItem(
                          Icons.receipt_long,
                          'Lịch sử',
                          Colors.green,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MyBookingsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // DANH SÁCH PHÒNG GỢI Ý ĐẶT THÊM
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Khám phá phòng nổi bật',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/customer/rooms');
                          },
                          child: const Text('Xem tất cả'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ..._featuredRooms.map(
                      (room) => _buildFeaturedRoomCard(room),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  /// Card hiển thị thông tin phòng đang lưu trú kèm nút Checkout nhanh
  Widget _buildActiveBookingCard(Map<String, dynamic> booking) {
    final bool isCheckoutRequested = booking['Status'] == 'CHECKOUT_REQ';

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.blue.shade900,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isCheckoutRequested ? Colors.orange : Colors.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isCheckoutRequested ? 'Chờ Lễ tân Checkout' : 'Đang ở',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  'Mã: #${booking['BookingID']}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.meeting_room, color: Colors.white, size: 36),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phòng ${booking['RoomNumber']}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      booking['RoomType'],
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: Colors.white24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hạn trả phòng:',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                    Text(
                      booking['CheckOut'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                // NÚT TRẢ PHÒNG NHANH TẠI HOMEPAGE
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCheckoutRequested
                        ? Colors.grey.shade700
                        : Colors.orange.shade800,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyBookingsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.exit_to_app, size: 18),
                  label: Text(
                    isCheckoutRequested ? 'Xem trạng thái' : 'Yêu cầu Checkout',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Item dịch vụ icon dạng tròn
  Widget _buildServiceItem(
    IconData icon,
    String label,
    Color color, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap ?? () {},
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: color.withOpacity(0.12),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  /// Card danh sách phòng gợi ý
  Widget _buildFeaturedRoomCard(Map<String, dynamic> room) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.blue.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.king_bed, color: Colors.blue.shade900, size: 30),
        ),
        title: Text(
          'Phòng ${room['RoomNumber']} - ${room['Type']}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Giá: ${room['Price']} VNĐ / đêm'),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade900,
            foregroundColor: Colors.white,
          ),
          onPressed: () {},
          child: const Text('Đặt ngay'),
        ),
      ),
    );
  }
}
