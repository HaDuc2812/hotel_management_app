import 'package:flutter/material.dart';

class AdminBookingDetailScreen extends StatefulWidget {
  const AdminBookingDetailScreen({super.key});

  @override
  State<AdminBookingDetailScreen> createState() =>
      _AdminBookingDetailScreenState();
}

class _AdminBookingDetailScreenState extends State<AdminBookingDetailScreen> {
  Map<String, dynamic>? _booking;
  bool _isLoading = true;
  bool _isInit = true;
  String _selectedStatus = 'Pending';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic>) {
        _booking = args;
        _selectedStatus = _booking!['Status'] ?? 'Pending';
        _fetchBookingDetails(_booking!['BookingID']);
      } else {
        setState(() => _isLoading = false);
      }
      _isInit = false;
    }
  }

  void _fetchBookingDetails(dynamic bookingId) async {
    setState(() => _isLoading = true);

    // TODO: BACKEND - Call API: GET /api/v1/admin/bookings/$bookingId
    // Expected response format:
    // {
    //   "BookingID": 101,
    //   "CustomerName": "Nguyễn Văn A",
    //   "CustomerEmail": "customer@gmail.com",
    //   "CustomerPhone": "0987654321",
    //   "RoomNumber": "101",
    //   "RoomType": "Deluxe",
    //   "CheckIn": "2026-08-20",
    //   "CheckOut": "2026-08-22",
    //   "TotalPrice": 1000000,
    //   "PaymentStatus": "Paid", // "Paid" | "Unpaid"
    //   "Status": "Confirmed" // "Pending" | "Confirmed" | "Cancelled" | "CheckedIn" | "CheckedOut"
    // }

    await Future.delayed(const Duration(milliseconds: 300));
    setState(() => _isLoading = false);
  }

  void _updateBookingStatus() async {
    if (_booking == null) return;

    // TODO: BACKEND - Call API: PUT /api/v1/admin/bookings/${_booking!['BookingID']}/status
    // Payload: { "Status": _selectedStatus }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Cập nhật trạng thái đơn #${_booking!['BookingID']} thành công!',
        ),
      ),
    );

    Navigator.pop(
      context,
      true,
    ); // Trả về true để reload danh sách AdminBookingsScreen
  }

  @override
  Widget build(BuildContext context) {
    if (_booking == null && !_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chi tiết đơn đặt phòng')),
        body: const Center(
          child: Text('Không tìm thấy dữ liệu đơn đặt phòng.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Đơn đặt phòng #${_booking?['BookingID'] ?? ''}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Thẻ thông tin khách hàng
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Thông tin khách hàng',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Divider(height: 20),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.person),
                            title: Text(_booking?['CustomerName'] ?? 'N/A'),
                            subtitle: Text(
                              '${_booking?['CustomerEmail'] ?? ''} • ${_booking?['CustomerPhone'] ?? ''}',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Thẻ thông tin phòng & thời gian
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Chi tiết đặt phòng',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Số phòng:'),
                              Text(
                                'Phòng ${_booking?['RoomNumber'] ?? 'N/A'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Ngày nhận phòng:'),
                              Text(_booking?['CheckIn'] ?? 'N/A'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Ngày trả phòng:'),
                              Text(_booking?['CheckOut'] ?? 'N/A'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Tổng tiền:'),
                              Text(
                                '${_booking?['TotalPrice'] ?? 0} VNĐ',
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Thẻ cập nhật trạng thái đơn
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cập nhật trạng thái đơn',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _selectedStatus,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Pending',
                                child: Text('Chờ xử lý (Pending)'),
                              ),
                              DropdownMenuItem(
                                value: 'Confirmed',
                                child: Text('Đã xác nhận (Confirmed)'),
                              ),
                              DropdownMenuItem(
                                value: 'CheckedIn',
                                child: Text('Đã nhận phòng (Checked In)'),
                              ),
                              DropdownMenuItem(
                                value: 'CheckedOut',
                                child: Text('Đã trả phòng (Checked Out)'),
                              ),
                              DropdownMenuItem(
                                value: 'Cancelled',
                                child: Text('Hủy đơn (Cancelled)'),
                              ),
                            ],
                            onChanged: (val) =>
                                setState(() => _selectedStatus = val!),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: ElevatedButton(
                              onPressed: _updateBookingStatus,
                              child: const Text('Lưu thay đổi trạng thái'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
