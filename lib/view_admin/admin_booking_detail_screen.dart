import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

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
  String _selectedStatus = 'PENDING';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic>) {
        _booking = args;
        _selectedStatus = _booking!['Status'] ?? 'PENDING';
      }
      setState(() => _isLoading = false);
      _isInit = false;
    }
  }

  void _updateBookingStatus() async {
    if (_booking == null) return;
    final bookingId = _booking!['_id'] ?? _booking!['BookingID'];

    setState(() => _isLoading = true);

    final result = await AdminService.updateBookingStatus(
      bookingId.toString(),
      _selectedStatus,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cập nhật trạng thái đơn thành $_selectedStatus!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true); // Reload danh sách
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Cập nhật trạng thái thất bại!'),
          backgroundColor: Colors.red,
        ),
      );
    }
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
                            initialValue: _selectedStatus.toUpperCase(),
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'PENDING',
                                child: Text('Chờ xử lý (Pending)'),
                              ),
                              DropdownMenuItem(
                                value: 'CONFIRMED',
                                child: Text('Đã xác nhận (Confirmed)'),
                              ),
                              DropdownMenuItem(
                                value: 'CHECKED_IN',
                                child: Text('Đã nhận phòng (Checked In)'),
                              ),
                              DropdownMenuItem(
                                value: 'CHECKED_OUT',
                                child: Text('Đã trả phòng (Checked Out)'),
                              ),
                              DropdownMenuItem(
                                value: 'CANCELLED',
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
