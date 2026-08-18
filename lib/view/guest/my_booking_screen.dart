import 'package:flutter/material.dart';
import 'package:hotel_manager/view/guest/checkout_guidedance_screen.dart';

/*
================================================================================
TODO: BACKEND INTEGRATION - MY BOOKINGS & CHECKOUT REQUEST
================================================================================
1. API GET LỊCH SỬ/ĐƠN ĐẶT PHÒNG:
   GET /api/v1/customer/my-bookings
   Headers: { "Authorization": "Bearer <CUSTOMER_JWT_TOKEN>" }

2. API GỬI YÊU CẦU CHECK-OUT:
   POST /api/v1/customer/bookings/{bookingId}/checkout-request
   Headers: { "Authorization": "Bearer <CUSTOMER_JWT_TOKEN>" }

3. CÁC TRẠNG THÁI BOOKING (Enum Status):
   - 'PENDING'      : Chờ xác nhận/Chờ cọc
   - 'CONFIRMED'    : Đã xác nhận (Chưa check-in)
   - 'IN_HOUSE'     : Đang lưu trú tại khách sạn (Chỉ trạng thái này mới hiển thị nút Checkout)
   - 'CHECKOUT_REQ' : Đã gửi yêu cầu Checkout (Đang chờ Lễ tân duyệt)
   - 'COMPLETED'    : Đã trả phòng & thanh toán xong
   - 'CANCELLED'    : Đã hủy
================================================================================
*/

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

    // TODO [BACKEND]: Fetch data thực tế từ API GET /api/v1/customer/my-bookings
    await Future.delayed(const Duration(milliseconds: 300));

    setState(() {
      _myBookings = [
        {
          "BookingID": 101,
          "RoomNumber": "101",
          "CheckIn": "2026-08-18",
          "CheckOut": "2026-08-20",
          "TotalPrice": 1000000,
          "Status": "IN_HOUSE", // Đang ở -> Cho phép Checkout
        },
        {
          "BookingID": 102,
          "RoomNumber": "201",
          "CheckIn": "2026-09-01",
          "CheckOut": "2026-09-03",
          "TotalPrice": 2400000,
          "Status": "CONFIRMED", // Chưa đến ngày ở
        },
      ];
      _isLoading = false;
    });
  }

  /// Gửi yêu cầu Checkout lên Backend và điều hướng sang trang Hướng dẫn
  void _requestCheckout(Map<String, dynamic> booking) async {
    // Hiển thị dialog xác nhận
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận trả phòng'),
        content: Text(
          'Bạn có chắc chắn muốn gửi yêu cầu trả phòng ${booking['RoomNumber']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.shade800,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Xác nhận',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // TODO [BACKEND]: Gọi API POST /api/v1/customer/bookings/${booking['BookingID']}/checkout-request

    // Cập nhật trạng thái tạm thời trên UI
    setState(() {
      booking['Status'] = 'CHECKOUT_REQ';
    });

    if (!mounted) return;

    // Điều hướng sang màn hình Hướng dẫn xuống Lễ tân nhận hóa đơn
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutGuidanceScreen(booking: booking),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử đặt phòng'),
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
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
                final String status = booking['Status'];
                final bool isInHouse = status == 'IN_HOUSE';
                final bool isReq = status == 'CHECKOUT_REQ';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Mã đơn: #${booking['BookingID']} - Phòng ${booking['RoomNumber']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            _buildStatusBadge(status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Thời gian: ${booking['CheckIn']} đến ${booking['CheckOut']}\nTổng tiền: ${booking['TotalPrice']} VNĐ',
                          style: const TextStyle(
                            color: Colors.black54,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Divider(),

                        // Hàng chứa các nút thao tác
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  '/customer/booking-confirmation',
                                  arguments: booking,
                                );
                              },
                              icon: const Icon(Icons.info_outline, size: 18),
                              label: const Text('Chi tiết'),
                            ),

                            // NÚT REQUEST CHECKOUT: Chỉ hiển thị khi đang ở (IN_HOUSE)
                            if (isInHouse)
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange.shade800,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => _requestCheckout(booking),
                                icon: const Icon(Icons.exit_to_app, size: 18),
                                label: const Text('Yêu cầu Checkout'),
                              ),

                            // Nút xem hướng dẫn nếu đã gửi Yêu cầu trước đó
                            if (isReq)
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.orange.shade900,
                                  side: BorderSide(
                                    color: Colors.orange.shade900,
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          CheckoutGuidanceScreen(
                                            booking: booking,
                                          ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.receipt_long, size: 18),
                                label: const Text('Xem Hướng Dẫn'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  // Widget hiển thị Tag trạng thái
  Widget _buildStatusBadge(String status) {
    Color bg = Colors.grey;
    String text = status;

    switch (status) {
      case 'IN_HOUSE':
        bg = Colors.green;
        text = 'Đang ở';
        break;
      case 'CHECKOUT_REQ':
        bg = Colors.orange.shade800;
        text = 'Chờ Checkout';
        break;
      case 'CONFIRMED':
        bg = Colors.blue;
        text = 'Đã xác nhận';
        break;
      case 'COMPLETED':
        bg = Colors.grey.shade700;
        text = 'Đã trả phòng';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: bg),
      ),
      child: Text(
        text,
        style: TextStyle(color: bg, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
