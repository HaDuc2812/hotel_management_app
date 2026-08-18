import 'package:flutter/material.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _paymentMethod = 'Banking';
  bool _isSubmitting = false;

  void _submitBooking(Map<String, dynamic> bookingDraft) async {
    setState(() => _isSubmitting = true);

    // TODO: BACKEND - Call API: POST /api/v1/bookings
    // Payload required by ERD:
    // {
    //   "FK_UserID": <CURRENT_USER_ID>,
    //   "FK_RoomID": bookingDraft['RoomID'],
    //   "CheckInDate": bookingDraft['CheckInDate'],
    //   "CheckOutDate": bookingDraft['CheckOutDate'],
    //   "NumberOfGuests": bookingDraft['NumberOfGuests'],
    //   "TotalAmount": bookingDraft['TotalAmount'],
    //   "PaymentMethod": _paymentMethod
    // }

    await Future.delayed(const Duration(seconds: 1)); // Demo delay
    setState(() => _isSubmitting = false);

    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/customer/booking-confirmation',
        (route) => route.isFirst,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingDraft =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {'TotalAmount': 500000.0};

    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tổng tiền:', style: TextStyle(fontSize: 16)),
            Text(
              '${bookingDraft['TotalAmount']} VNĐ',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const Divider(height: 32),

            const Text(
              'Phương thức thanh toán:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            RadioListTile(
              title: const Text('Chuyển khoản Ngân hàng'),
              value: 'Banking',
              groupValue: _paymentMethod,
              onChanged: (val) =>
                  setState(() => _paymentMethod = val.toString()),
            ),
            RadioListTile(
              title: const Text('Thanh toán tại lễ tân'),
              value: 'Cash',
              groupValue: _paymentMethod,
              onChanged: (val) =>
                  setState(() => _paymentMethod = val.toString()),
            ),

            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting
                    ? null
                    : () => _submitBooking(bookingDraft),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Xác nhận đặt phòng'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
