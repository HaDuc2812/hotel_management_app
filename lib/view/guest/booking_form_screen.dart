import 'package:flutter/material.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  DateTime _checkInDate = DateTime.now();
  DateTime _checkOutDate = DateTime.now().add(const Duration(days: 1));
  int _numberOfGuests = 1;

  void _proceedToPayment(Map<String, dynamic> room) {
    final int days = _checkOutDate.difference(_checkInDate).inDays;
    final double price = (room['Price'] as num).toDouble();
    final double totalAmount = (days > 0 ? days : 1) * price;

    // TODO: BACKEND - Validate room availability for selected dates before moving forward
    // API: GET /api/v1/rooms/${room['RoomID']}/check-availability?checkIn=...&checkOut=...

    final bookingDraft = {
      'RoomID': room['RoomID'],
      'RoomNumber': room['RoomNumber'],
      'CheckInDate': _checkInDate.toIso8601String(),
      'CheckOutDate': _checkOutDate.toIso8601String(),
      'NumberOfGuests': _numberOfGuests,
      'TotalAmount': totalAmount,
    };

    Navigator.pushNamed(context, '/customer/payment', arguments: bookingDraft);
  }

  @override
  Widget build(BuildContext context) {
    final room =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {'RoomID': 1, 'RoomNumber': '101', 'Price': 500000};

    return Scaffold(
      appBar: AppBar(title: const Text('Thông tin đặt phòng')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Phòng chọn: ${room['RoomNumber']}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text('Giá phòng: ${room['Price']} VNĐ / đêm'),
            const Divider(height: 32),

            ListTile(
              title: const Text('Ngày nhận phòng (Check-in)'),
              subtitle: Text(
                '${_checkInDate.day}/${_checkInDate.month}/${_checkInDate.year}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _checkInDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 90)),
                );
                if (date != null) setState(() => _checkInDate = date);
              },
            ),

            ListTile(
              title: const Text('Ngày trả phòng (Check-out)'),
              subtitle: Text(
                '${_checkOutDate.day}/${_checkOutDate.month}/${_checkOutDate.year}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _checkOutDate,
                  firstDate: _checkInDate.add(const Duration(days: 1)),
                  lastDate: DateTime.now().add(const Duration(days: 90)),
                );
                if (date != null) setState(() => _checkOutDate = date);
              },
            ),

            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Số khách:', style: TextStyle(fontSize: 16)),
                DropdownButton<int>(
                  value: _numberOfGuests,
                  items: [1, 2, 3, 4]
                      .map(
                        (e) =>
                            DropdownMenuItem(value: e, child: Text('$e người')),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _numberOfGuests = val!),
                ),
              ],
            ),

            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _proceedToPayment(room),
                child: const Text('Tiếp tục thanh toán'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
