import 'package:flutter/material.dart';
import '../../services/customer_service.dart';

class CustomerBookingDetailScreen extends StatefulWidget {
  const CustomerBookingDetailScreen({super.key});

  @override
  State<CustomerBookingDetailScreen> createState() => _CustomerBookingDetailScreenState();
}

class _CustomerBookingDetailScreenState extends State<CustomerBookingDetailScreen> {
  bool _isCancelling = false;

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0 ₫';
    final n = num.tryParse(amount.toString()) ?? 0;
    return '${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} ₫';
  }

  String _formatDate(dynamic dateStr) {
    if (dateStr == null) return '---';
    try {
      final d = DateTime.parse(dateStr.toString()).toLocal();
      final day = d.day.toString().padLeft(2, '0');
      final month = d.month.toString().padLeft(2, '0');
      final year = d.year;
      return '$day/$month/$year';
    } catch (_) {
      return dateStr.toString();
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return Colors.orange;
      case 'CONFIRMED':
        return Colors.blue.shade700;
      case 'CHECKED_IN':
        return Colors.green.shade700;
      case 'CHECKED_OUT':
        return Colors.purple.shade700;
      case 'CANCELLED':
        return Colors.red.shade700;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return 'Chờ xác nhận';
      case 'CONFIRMED':
        return 'Đã xác nhận';
      case 'CHECKED_IN':
        return 'Đang lưu trú';
      case 'CHECKED_OUT':
        return 'Đã trả phòng';
      case 'CANCELLED':
        return 'Đã hủy đơn';
      default:
        return status;
    }
  }

  void _confirmCancelBooking(Map<String, dynamic> booking) {
    final bookingId = booking['_id'] ?? '';
    final roomNumber = (booking['roomId'] is Map) ? booking['roomId']['roomNumber'] : '---';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text('Xác nhận hủy đơn'),
          ],
        ),
        content: Text(
          'Bạn có chắc chắn muốn hủy đơn đặt Phòng $roomNumber không?\n\nSau khi hủy, phòng sẽ được mở lại cho khách khác.',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Giữ lại đơn', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _isCancelling = true);
              final res = await CustomerService.cancelBooking(bookingId);
              setState(() => _isCancelling = false);

              if (mounted) {
                if (res['success'] == true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Hủy đơn đặt phòng thành công!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.pop(context, true); // Pop về và refresh
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(res['message'] ?? 'Hủy đơn thất bại'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Đồng ý hủy', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};

    final bookingId = (booking['_id'] ?? '').toString();
    final status = (booking['status'] ?? 'CONFIRMED').toString().toUpperCase();
    final room = booking['roomId'];
    final roomNumber = (room is Map ? room['roomNumber'] : '---').toString();
    final roomTypeObj = room is Map ? room['roomTypeId'] : null;
    final roomTypeName = (roomTypeObj is Map ? roomTypeObj['typeName'] : 'Tiêu chuẩn').toString();
    final floor = (room is Map ? room['floor'] : 1) ?? 1;

    final customerName = (booking['customerName'] ?? 'Khách hàng').toString();
    final phone = (booking['phone'] ?? 'Chưa cung cấp').toString();
    final idCard = (booking['identityCard'] ?? '').toString();
    final note = (booking['note'] ?? '').toString();
    final numberOfGuests = booking['numberOfGuests'] ?? 1;

    final checkIn = booking['checkInDate'];
    final checkOut = booking['checkOutDate'];

    int nights = 1;
    try {
      if (checkIn != null && checkOut != null) {
        final d1 = DateTime.parse(checkIn.toString());
        final d2 = DateTime.parse(checkOut.toString());
        nights = d2.difference(d1).inDays;
        if (nights <= 0) nights = 1;
      }
    } catch (_) {}

    final totalAmount = booking['totalAmount'] ?? booking['totalPrice'] ?? 0;
    final pricePerNight = nights > 0 ? (totalAmount / nights) : totalAmount;

    final canCancel = status == 'CONFIRMED' || status == 'PENDING';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết đơn đặt phòng'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Mã đơn + Trạng thái
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              color: Colors.blue.shade900,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'MÃ ĐƠN: #${bookingId.isNotEmpty ? (bookingId.length > 8 ? bookingId.substring(bookingId.length - 8).toUpperCase() : bookingId.toUpperCase()) : "---"}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            letterSpacing: 1,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getStatusColor(status),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _getStatusText(status),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Phòng $roomNumber - $roomTypeName',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tầng $floor • Khách sạn sang trọng',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 1. THỜI GIAN LƯU TRÚ
            const Text(
              '1. Thời gian lưu trú',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.login, color: Colors.green, size: 22),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Ngày nhận phòng (Check-in)', style: TextStyle(color: Colors.grey, fontSize: 12)),
                            Text(_formatDate(checkIn), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      children: [
                        const Icon(Icons.logout, color: Colors.red, size: 22),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Ngày trả phòng (Check-out)', style: TextStyle(color: Colors.grey, fontSize: 12)),
                            Text(_formatDate(checkOut), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.nightlight_round, color: Colors.indigo, size: 20),
                            const SizedBox(width: 8),
                            Text('Thời gian ở: $nights đêm', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.group, color: Colors.indigo, size: 20),
                            const SizedBox(width: 8),
                            Text('$numberOfGuests khách', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. THÔNG TIN KHÁCH ĐẶT
            const Text(
              '2. Thông tin khách hàng',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  children: [
                    _buildInfoRow(Icons.person, 'Họ và tên', customerName),
                    const Divider(height: 16),
                    _buildInfoRow(Icons.phone, 'Số điện thoại', phone),
                    if (idCard.isNotEmpty) ...[
                      const Divider(height: 16),
                      _buildInfoRow(Icons.badge, 'Số CCCD/Hộ chiếu', idCard),
                    ],
                    if (note.isNotEmpty) ...[
                      const Divider(height: 16),
                      _buildInfoRow(Icons.note, 'Ghi chú', note),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. CHI TIẾT THANH TOÁN
            const Text(
              '3. Chi tiết thanh toán',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Giá phòng / đêm ($nights đêm)', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                        Text(_formatCurrency(pricePerNight), style: const TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Phí dịch vụ & Tiện ích', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        Text('Miễn phí', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tổng thanh toán:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(
                          _formatCurrency(totalAmount),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // NÚT HỦY ĐƠN
            if (canCancel)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: _isCancelling
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.red))
                      : const Icon(Icons.cancel_outlined),
                  label: const Text(
                    'Hủy đơn đặt phòng này',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  onPressed: _isCancelling ? null : () => _confirmCancelBooking(booking),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blueGrey),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
      ],
    );
  }
}
