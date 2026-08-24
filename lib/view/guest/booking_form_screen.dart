import 'package:flutter/material.dart';
import '../../services/customer_service.dart';
import '../../services/auth_service.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _idCardCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  DateTime _checkInDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  DateTime _checkOutDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day).add(const Duration(days: 1));
  int _numberOfGuests = 1;

  bool _isCheckingAvailability = false;
  bool _isAvailable = true;
  String _availabilityMsg = 'Phòng sẵn sàng phục vụ trong khoảng thời gian này!';
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final user = await AuthService.getCurrentUser();
    if (user != null && mounted) {
      setState(() {
        if (_nameCtrl.text.isEmpty && user['fullName'] != null && user['fullName'].toString().trim().isNotEmpty) {
          _nameCtrl.text = user['fullName'].toString().trim();
        }
        if (_phoneCtrl.text.isEmpty && user['phone'] != null && user['phone'].toString().trim().isNotEmpty) {
          _phoneCtrl.text = user['phone'].toString().trim();
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInitialized) {
      _hasInitialized = true;
      if (!_checkOutDate.isAfter(_checkInDate)) {
        _checkOutDate = _checkInDate.add(const Duration(days: 1));
      }
      final room = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
      final roomId = (room['_id'] ?? room['RoomID'] ?? '').toString();
      if (roomId.isNotEmpty) {
        _checkRoomAvailability(roomId);
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _idCardCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkRoomAvailability(String roomId) async {
    if (roomId.isEmpty) return;

    setState(() {
      _isCheckingAvailability = true;
    });

    final res = await CustomerService.checkAvailability(
      roomId: roomId,
      checkInDate: _checkInDate,
      checkOutDate: _checkOutDate,
    );

    if (!mounted) return;
    setState(() {
      _isCheckingAvailability = false;
      if (res['success'] == true) {
        _isAvailable = res['available'] == true;
        _availabilityMsg = res['message'] ?? (_isAvailable ? 'Phòng còn trống' : 'Phòng đã có khách đặt');
      } else {
        _isAvailable = true;
        _availabilityMsg = 'Phòng sẵn sàng phục vụ';
      }
    });
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0 ₫';
    final n = num.tryParse(amount.toString()) ?? 0;
    return '${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} ₫';
  }

  void _proceedToPayment(Map<String, dynamic> room) {
    if (!_isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_availabilityMsg),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final int diff = _checkOutDate.difference(_checkInDate).inDays;
    final int nights = diff > 0 ? diff : 1;
    final double price = (room['Price'] as num?)?.toDouble() ?? 500000.0;
    final double totalAmount = nights * price;

    final bookingDraft = {
      'roomId': room['_id'] ?? room['RoomID'],
      'roomNumber': room['RoomNumber'],
      'roomType': room['RoomType'],
      'pricePerNight': price,
      'checkInDate': _checkInDate,
      'checkOutDate': _checkOutDate,
      'nights': nights,
      'numberOfGuests': _numberOfGuests,
      'customerName': _nameCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'identityCard': _idCardCtrl.text.trim(),
      'note': _noteCtrl.text.trim(),
      'totalAmount': totalAmount,
    };

    Navigator.pushNamed(
      context,
      '/customer/payment',
      arguments: bookingDraft,
    );
  }

  @override
  Widget build(BuildContext context) {
    final room = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {
      "_id": "0",
      "RoomNumber": "101",
      "RoomType": "Tiêu chuẩn",
      "Price": 500000,
    };

    final roomId = (room['_id'] ?? room['RoomID'] ?? '').toString();
    final String roomTypeName = (room['RoomType'] ??
            (room['roomTypeId'] is Map ? room['roomTypeId']['typeName'] : null) ??
            room['roomType'] ??
            'Tiêu chuẩn')
        .toString();
    final dynamic capVal = room['capacity'] ?? (room['roomTypeId'] is Map ? room['roomTypeId']['capacity'] : null);
    
    int maxGuests = 4;
    if (capVal != null && int.tryParse(capVal.toString()) != null && int.parse(capVal.toString()) > 0) {
      maxGuests = int.parse(capVal.toString());
    } else {
      final t = roomTypeName.toLowerCase();
      if (t.contains('đơn') || t.contains('single')) {
        maxGuests = 2;
      } else if (t.contains('đôi') || t.contains('double') || t.contains('twin')) {
        maxGuests = 4;
      } else if (t.contains('deluxe')) {
        maxGuests = 6;
      } else if (t.contains('suite') || t.contains('vip') || t.contains('duplex') || t.contains('tổng thống') || t.contains('penthouse') || t.contains('luxury')) {
        maxGuests = 10;
      } else {
        maxGuests = 4;
      }
    }

    if (_numberOfGuests > maxGuests) {
      _numberOfGuests = maxGuests;
    }

    final int diff = _checkOutDate.difference(_checkInDate).inDays;
    final int nights = diff > 0 ? diff : 1;
    final double price = (room['Price'] as num?)?.toDouble() ?? 500000.0;
    final double estimatedTotal = nights * price;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông tin đặt phòng'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Card thông tin phòng tóm tắt
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade700,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.hotel, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Phòng ${room['RoomNumber']} - ${room['RoomType']}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Giá: ${_formatCurrency(price)} / đêm',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.blue.shade900,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                '1. Thời gian lưu trú',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.login, color: Colors.green),
                      title: const Text('Ngày nhận phòng (Check-in)'),
                      subtitle: Text(
                        '${_checkInDate.day}/${_checkInDate.month}/${_checkInDate.year}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      trailing: const Icon(Icons.edit_calendar),
                      onTap: () async {
                        final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _checkInDate.isBefore(today) ? today : _checkInDate,
                          firstDate: today,
                          lastDate: today.add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          setState(() {
                            _checkInDate = date;
                            if (!_checkOutDate.isAfter(_checkInDate)) {
                              _checkOutDate = _checkInDate.add(const Duration(days: 1));
                            }
                          });
                          _checkRoomAvailability(roomId);
                        }
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout, color: Colors.red),
                      title: const Text('Ngày trả phòng (Check-out)'),
                      subtitle: Text(
                        '${_checkOutDate.day}/${_checkOutDate.month}/${_checkOutDate.year}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      trailing: const Icon(Icons.edit_calendar),
                      onTap: () async {
                        final minCheckOut = _checkInDate.add(const Duration(days: 1));
                        final maxDate = minCheckOut.add(const Duration(days: 365));
                        DateTime safeInitial = _checkOutDate;
                        if (safeInitial.isBefore(minCheckOut)) {
                          safeInitial = minCheckOut;
                        } else if (safeInitial.isAfter(maxDate)) {
                          safeInitial = maxDate;
                        }

                        final date = await showDatePicker(
                          context: context,
                          initialDate: safeInitial,
                          firstDate: minCheckOut,
                          lastDate: maxDate,
                        );
                        if (date != null) {
                          setState(() => _checkOutDate = date);
                          _checkRoomAvailability(roomId);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // KHUNG THÔNG BÁO TÌNH TRẠNG PHÒNG TRỰC TIẾP (LIVE AVAILABILITY BADGE)
              if (_isCheckingAvailability)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: const [
                      SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                      SizedBox(width: 10),
                      Text('Đang kiểm tra lịch trống phòng...', style: TextStyle(fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                )
              else if (_isAvailable)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade400),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '✓ Phòng sẵn sàng phục vụ ($nights đêm lưu trú)',
                          style: TextStyle(color: Colors.green.shade900, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade400),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Phòng không khả dụng trong khoảng thời gian này!',
                              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13.5),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _availabilityMsg,
                              style: TextStyle(color: Colors.red.shade900, fontSize: 12.5),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              '👉 Vui lòng chọn ngày nhận/trả phòng khác hoặc quay lại chọn phòng khác.',
                              style: TextStyle(color: Colors.black87, fontSize: 12, fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),

              const Text(
                '2. Thông tin khách lưu trú',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Họ và tên khách hàng *',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Vui lòng nhập họ tên' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại liên hệ *',
                  prefixIcon: Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Vui lòng nhập số điện thoại' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _idCardCtrl,
                decoration: const InputDecoration(
                  labelText: 'Số CCCD / Hộ chiếu (Tùy chọn)',
                  prefixIcon: Icon(Icons.badge_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                key: ValueKey('guest_dropdown_${maxGuests}_$_numberOfGuests'),
                initialValue: _numberOfGuests > maxGuests ? maxGuests : _numberOfGuests,
                decoration: InputDecoration(
                  labelText: 'Số lượng khách (Tối đa $maxGuests người)',
                  prefixIcon: const Icon(Icons.group_outlined),
                  border: const OutlineInputBorder(),
                  helperText: '$roomTypeName: Tối đa $maxGuests khách',
                ),
                items: List.generate(maxGuests, (index) => index + 1)
                    .map((e) => DropdownMenuItem(value: e, child: Text('$e người')))
                    .toList(),
                onChanged: (val) => setState(() => _numberOfGuests = val ?? 1),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Yêu cầu đặc biệt / Ghi chú',
                  hintText: 'VD: Nhận phòng sớm, phòng tầng cao...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              // Bảng tóm tắt tiền tạm tính
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tạm tính ($nights đêm)', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                        const Text('Tổng thanh toán:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                    Text(
                      _formatCurrency(estimatedTotal),
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue.shade800),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isAvailable ? Theme.of(context).primaryColor : Colors.grey.shade400,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: Icon(_isAvailable ? Icons.payment : Icons.block),
                  label: Text(
                    _isAvailable
                        ? 'Tiếp tục chọn phương thức thanh toán'
                        : 'Phòng đã có người đặt (Không khả dụng)',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  onPressed: (_isAvailable && !_isCheckingAvailability)
                      ? () => _proceedToPayment(room)
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
