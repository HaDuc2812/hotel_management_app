import 'package:flutter/material.dart';
import '../../services/customer_service.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _paymentMethod = 'BANK_TRANSFER';
  bool _isSubmitting = false;

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0 ₫';
    final n = num.tryParse(amount.toString()) ?? 0;
    return '${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} ₫';
  }

  void _submitBooking(Map<String, dynamic> draft) async {
    setState(() => _isSubmitting = true);

    final roomId = draft['roomId']?.toString() ?? '';
    final checkIn = draft['checkInDate'] is DateTime
        ? draft['checkInDate'] as DateTime
        : DateTime.parse(draft['checkInDate'].toString());
    final checkOut = draft['checkOutDate'] is DateTime
        ? draft['checkOutDate'] as DateTime
        : DateTime.parse(draft['checkOutDate'].toString());

    final result = await CustomerService.createBooking(
      roomId: roomId,
      checkInDate: checkIn,
      checkOutDate: checkOut,
      numberOfGuests: draft['numberOfGuests'],
      customerName: draft['customerName'],
      phone: draft['phone'],
      identityCard: draft['identityCard'],
      note: draft['note'],
      paymentMethod: _paymentMethod,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result['success'] == true) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 8),
              Text('Đặt phòng thành công!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cảm ơn quý khách ${draft['customerName']} đã tin tưởng lựa chọn khách sạn!'),
              const SizedBox(height: 10),
              Text('• Phòng: ${draft['roomNumber']} (${draft['roomType']})'),
              Text('• Thời gian: ${checkIn.day}/${checkIn.month} - ${checkOut.day}/${checkOut.month}/${checkOut.year} (${draft['nights']} đêm)'),
              Text('• Tổng thanh toán: ${_formatCurrency(draft['totalAmount'])}'),
              Text('• Phương thức: ${_getPaymentMethodLabel(_paymentMethod)}'),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/customer/my-bookings',
                  (route) => route.isFirst,
                );
              },
              child: const Text('Xem lịch sử đơn đặt', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Đặt phòng thất bại. Vui lòng thử lại!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getPaymentMethodLabel(String method) {
    switch (method) {
      case 'BANK_TRANSFER':
        return 'Chuyển khoản Ngân hàng (QR Code)';
      case 'MOMO':
        return 'Ví điện tử MoMo';
      case 'VNPAY':
        return 'Cổng VNPay';
      case 'CASH':
      default:
        return 'Thanh toán tại quầy Lễ tân khi nhận phòng';
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {
      'roomNumber': '101',
      'roomType': 'Tiêu chuẩn',
      'nights': 1,
      'totalAmount': 500000.0,
      'checkInDate': DateTime.now(),
      'checkOutDate': DateTime.now().add(const Duration(days: 1)),
    };

    final total = draft['totalAmount'] ?? 500000.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Xác nhận & Thanh toán')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card tóm tắt hóa đơn
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tóm tắt đơn đặt phòng',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const Divider(height: 20),
                    _buildSummaryRow('Phòng:', 'Phòng ${draft['roomNumber']} - ${draft['roomType']}'),
                    _buildSummaryRow('Thời gian ở:', '${draft['nights']} đêm'),
                    if (draft['customerName'] != null && draft['customerName'].toString().isNotEmpty)
                      _buildSummaryRow('Khách hàng:', draft['customerName'].toString()),
                    if (draft['phone'] != null && draft['phone'].toString().isNotEmpty)
                      _buildSummaryRow('Số điện thoại:', draft['phone'].toString()),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tổng thanh toán:',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          _formatCurrency(total),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Chọn phương thức thanh toán',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Danh sách lựa chọn thanh toán
            _buildPaymentOption(
              value: 'BANK_TRANSFER',
              title: 'Chuyển khoản Ngân hàng (QR Code)',
              subtitle: 'Chuyển khoản nhanh qua VietQR 24/7',
              icon: Icons.qr_code_2,
              iconColor: Colors.blue,
            ),
            _buildPaymentOption(
              value: 'MOMO',
              title: 'Ví điện tử MoMo',
              subtitle: 'Thanh toán trực tiếp qua ứng dụng MoMo',
              icon: Icons.account_balance_wallet,
              iconColor: Colors.pink,
            ),
            _buildPaymentOption(
              value: 'VNPAY',
              title: 'Cổng thanh toán VNPay',
              subtitle: 'Thẻ ATM nội địa / Visa / Mastercard',
              icon: Icons.credit_card,
              iconColor: Colors.red,
            ),
            _buildPaymentOption(
              value: 'CASH',
              title: 'Thanh toán tại quầy lễ tân',
              subtitle: 'Thanh toán bằng tiền mặt khi làm thủ tục nhận phòng',
              icon: Icons.money,
              iconColor: Colors.green,
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _isSubmitting ? null : () => _submitBooking(draft),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'Xác nhận đặt phòng',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade700, fontSize: 13.5)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
  }) {
    final isSelected = _paymentMethod == value;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected ? Colors.blue.shade700 : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withAlpha(25),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: Radio<String>(
          value: value,
          groupValue: _paymentMethod,
          onChanged: (val) {
            if (val != null) setState(() => _paymentMethod = val);
          },
        ),
        onTap: () => setState(() => _paymentMethod = value),
      ),
    );
  }
}
