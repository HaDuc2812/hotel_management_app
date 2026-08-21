import 'package:flutter/material.dart';
import '../../services/customer_service.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  List<Map<String, dynamic>> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMyBookings();
  }

  Future<void> _fetchMyBookings() async {
    setState(() => _isLoading = true);
    final result = await CustomerService.getMyBookings();

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        final List list = result['data'] ?? [];
        _bookings = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    });
  }

  void _handleCancelBooking(Map<String, dynamic> booking) async {
    final bookingId = booking['_id']?.toString() ?? '';
    final room = booking['roomId'];
    final roomNumber = room is Map ? room['roomNumber'] : 'đã chọn';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xác nhận hủy đặt phòng'),
        content: Text('Bạn có chắc chắn muốn hủy đơn đặt phòng $roomNumber không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Không')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hủy đơn', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final result = await CustomerService.cancelBooking(bookingId);
    if (!mounted) return;

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã hủy đơn đặt phòng thành công!'), backgroundColor: Colors.green),
      );
      _fetchMyBookings();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Lỗi khi hủy đơn!'), backgroundColor: Colors.red),
      );
    }
  }

  String _formatDate(dynamic dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr.toString()).toLocal();
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year;
      return '$day/$month/$year';
    } catch (_) {
      return dateStr.toString();
    }
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0 ₫';
    final n = num.tryParse(amount.toString()) ?? 0;
    return '${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} ₫';
  }

  List<Map<String, dynamic>> _filterBookings(String filter) {
    if (filter == 'ALL') return _bookings;
    if (filter == 'CONFIRMED') {
      return _bookings.where((b) => b['status'] == 'CONFIRMED' || b['status'] == 'PENDING').toList();
    }
    if (filter == 'CHECKED_IN') {
      return _bookings.where((b) => b['status'] == 'CHECKED_IN').toList();
    }
    if (filter == 'HISTORY') {
      return _bookings.where((b) => b['status'] == 'CHECKED_OUT' || b['status'] == 'CANCELLED').toList();
    }
    return _bookings;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Đơn đặt phòng của tôi'),
          bottom: TabBar(
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Tất cả (${_bookings.length})'),
              Tab(text: 'Sắp tới (${_filterBookings('CONFIRMED').length})'),
              Tab(text: 'Đang ở (${_filterBookings('CHECKED_IN').length})'),
              Tab(text: 'Lịch sử (${_filterBookings('HISTORY').length})'),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _buildBookingList(_filterBookings('ALL')),
                  _buildBookingList(_filterBookings('CONFIRMED')),
                  _buildBookingList(_filterBookings('CHECKED_IN')),
                  _buildBookingList(_filterBookings('HISTORY')),
                ],
              ),
      ),
    );
  }

  Widget _buildBookingList(List<Map<String, dynamic>> list) {
    if (list.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchMyBookings,
        child: ListView(
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.25),
            Center(
              child: Column(
                children: [
                  Icon(Icons.calendar_today_outlined, size: 60, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text('Chưa có đơn đặt phòng nào', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchMyBookings,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final booking = list[index];
          final room = booking['roomId'];
          final roomNumber = room is Map ? room['roomNumber'] : '---';
          final roomTypeObj = room is Map ? room['roomTypeId'] : null;
          final roomTypeName = roomTypeObj is Map ? roomTypeObj['typeName'] : 'Tiêu chuẩn';

          final status = (booking['status'] ?? 'CONFIRMED').toString().toUpperCase();
          final totalAmount = booking['totalAmount'] ?? booking['totalPrice'] ?? 0;
          final canCancel = status == 'CONFIRMED' || status == 'PENDING';

          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () async {
                final refreshed = await Navigator.pushNamed(
                  context,
                  '/customer/booking-details',
                  arguments: booking,
                );
                if (refreshed == true) {
                  _fetchMyBookings();
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.meeting_room, color: Colors.blue.shade800, size: 20),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Phòng $roomNumber',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        _buildStatusBadge(status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Hạng phòng: $roomTypeName',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.calendar_month, size: 15, color: Colors.grey.shade600),
                        const SizedBox(width: 6),
                        Text(
                          '${_formatDate(booking['checkInDate'])}  ➔  ${_formatDate(booking['checkOutDate'])}',
                          style: TextStyle(color: Colors.grey.shade800, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const Divider(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Tổng thanh toán', style: TextStyle(fontSize: 11, color: Colors.grey)),
                            Text(
                              _formatCurrency(totalAmount),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade900,
                              ),
                            ),
                          ],
                        ),
                        if (canCancel)
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.cancel_outlined, size: 16),
                            label: const Text('Hủy đặt phòng', style: TextStyle(fontSize: 12)),
                            onPressed: () => _handleCancelBooking(booking),
                          )
                        else if (status == 'CHECKED_IN')
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.purple.shade50,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.purple.shade300),
                            ),
                            child: const Text(
                              'Đang ở khách sạn',
                              style: TextStyle(color: Colors.purple, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          )
                        else
                          const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = Colors.blue;
    String text = 'Đã xác nhận';

    switch (status) {
      case 'PENDING':
        color = Colors.orange;
        text = 'Chờ xác nhận';
        break;
      case 'CONFIRMED':
        color = Colors.blue;
        text = 'Đã xác nhận';
        break;
      case 'CHECKED_IN':
        color = Colors.green.shade700;
        text = 'Đang ở';
        break;
      case 'CHECKED_OUT':
        color = Colors.grey.shade700;
        text = 'Đã trả phòng';
        break;
      case 'CANCELLED':
        color = Colors.red;
        text = 'Đã hủy';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.bold),
      ),
    );
  }
}
