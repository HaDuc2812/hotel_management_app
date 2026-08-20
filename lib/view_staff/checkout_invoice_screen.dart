import 'package:flutter/material.dart';
import '../../services/staff_service.dart';

class CheckoutInvoiceScreen extends StatefulWidget {
  const CheckoutInvoiceScreen({super.key});

  @override
  State<CheckoutInvoiceScreen> createState() => _CheckoutInvoiceScreenState();
}

class _CheckoutInvoiceScreenState extends State<CheckoutInvoiceScreen> {
  String _roomId = '';
  String _roomNumber = '';
  String _customerName = 'Đang tải...';
  String _bookingId = '';
  int _nights = 1;
  double _roomRatePerNight = 0;
  bool _isLoading = true;
  bool _isSubmitting = false;

  // Minibar
  final List<Map<String, dynamic>> _minibarServices = [
    {'id': 'S1', 'name': 'Nước suối Dasani', 'price': 15000, 'quantity': 0},
    {'id': 'S2', 'name': 'Lon Coca / Pepsi', 'price': 20000, 'quantity': 0},
    {'id': 'S3', 'name': 'Mì ly Omachi', 'price': 25000, 'quantity': 0},
    {'id': 'S4', 'name': 'Snack / Bimbim', 'price': 20000, 'quantity': 0},
  ];

  // Phụ phí thêm
  final List<Map<String, dynamic>> _surcharges = [];
  final _surchargeTitleController = TextEditingController();
  final _surchargeAmountController = TextEditingController();
  final _noteController = TextEditingController();

  String _paymentMethod = 'CASH';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_roomId.isEmpty) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map) {
        _roomId = (args['_id'] ?? args['RoomID'] ?? '').toString();
        _roomNumber = (args['RoomNumber'] ?? args['roomNumber'] ?? args['number'] ?? '').toString();
        _roomRatePerNight = (args['Price'] as num? ?? args['price'] as num? ?? 0).toDouble();
        _fetchActiveBooking();
      }
    }
  }

  void _fetchActiveBooking() async {
    setState(() => _isLoading = true);

    final res = await StaffService.getRoomActiveBooking(_roomId);

    if (!mounted) return;

    setState(() {
      if (res['success'] == true && res['data'] is Map) {
        final b = res['data'];
        _bookingId = (b['_id'] ?? '').toString();
        final user = b['userId'];
        _customerName = user is Map
            ? (user['fullName'] ?? b['customerName'] ?? 'Khách vãng lai')
            : (b['customerName'] ?? 'Khách vãng lai');

        if (b['checkInDate'] != null && b['checkOutDate'] != null) {
          final inDate = DateTime.tryParse(b['checkInDate'].toString()) ?? DateTime.now();
          final outDate = DateTime.tryParse(b['checkOutDate'].toString()) ?? DateTime.now();
          final diff = outDate.difference(inDate).inDays;
          _nights = diff > 0 ? diff : 1;
        }

        if (b['roomId'] is Map && b['roomId']['price'] != null) {
          _roomRatePerNight = (b['roomId']['price'] as num).toDouble();
        }
      }
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _surchargeTitleController.dispose();
    _surchargeAmountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double get _totalRoomPrice => _nights * _roomRatePerNight;

  double get _totalServicePrice {
    double total = 0;
    for (var item in _minibarServices) {
      total += (item['price'] as int) * (item['quantity'] as int);
    }
    return total;
  }

  double get _totalSurchargePrice {
    double total = 0;
    for (var item in _surcharges) {
      total += (item['amount'] as double);
    }
    return total;
  }

  double get _grandTotal => _totalRoomPrice + _totalServicePrice + _totalSurchargePrice;

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0đ';
    final num val =
        amount is num ? amount : (num.tryParse(amount.toString()) ?? 0);
    final formatted = val.toInt().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return '$formatted₫';
  }

  void _addSurcharge() {
    final title = _surchargeTitleController.text.trim();
    final amountText = _surchargeAmountController.text.trim();

    if (title.isEmpty || amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đầy đủ tên phụ phí và số tiền!')),
      );
      return;
    }

    final amount = double.tryParse(amountText) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Số tiền phụ phí phải lớn hơn 0!')),
      );
      return;
    }

    setState(() {
      _surcharges.add({'title': title, 'amount': amount});
      _surchargeTitleController.clear();
      _surchargeAmountController.clear();
    });

    Navigator.pop(context);
  }

  void _showAddSurchargeDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm khoản phụ phí'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _surchargeTitleController,
              decoration: const InputDecoration(
                labelText: 'Nội dung phụ phí',
                hintText: 'VD: Check-out trễ 2h, đồ đạc hỏng...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _surchargeAmountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Số tiền (VNĐ)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: _addSurcharge,
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  void _confirmCheckout() async {
    if (_bookingId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không tìm thấy mã đơn đặt phòng để thanh toán!')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final res = await StaffService.checkoutBooking(
      bookingId: _bookingId,
      finalAmount: _grandTotal,
      additionalCharges: [
        ..._minibarServices.where((s) => s['quantity'] > 0).map((s) => {
              'name': s['name'],
              'quantity': s['quantity'],
              'price': s['price'],
            }),
        ..._surcharges,
      ],
      paymentMethod: _paymentMethod,
      note: _noteController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res['success'] == true) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: Colors.green, size: 50),
          title: const Text('Check-out Thành Công!'),
          content: Text(
            'Phòng $_roomNumber đã hoàn tất trả phòng và chuyển sang trạng thái Cần dọn dẹp (CLEANING).\nTổng tiền thanh toán: ${_formatCurrency(_grandTotal)}',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context, true);
              },
              child: const Text('Đóng & Về Sơ Đồ Phòng'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Lỗi trả phòng!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hóa Đơn Check-out P.$_roomNumber'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header tóm tắt
                  Card(
                    color: Colors.blue.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: Colors.blue.shade200),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'PHÒNG $_roomNumber',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade900,
                                ),
                              ),
                              Text(
                                'Mã đơn: ${_bookingId.length > 6 ? _bookingId.substring(_bookingId.length - 6).toUpperCase() : _bookingId}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Khách hàng: $_customerName'),
                              Text('Lưu trú: $_nights đêm'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 2. Tiền phòng
                  const Text('1. Tiền phòng lưu trú', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Card(
                    child: ListTile(
                      title: Text('$_nights đêm x ${_formatCurrency(_roomRatePerNight)}'),
                      trailing: Text(
                        _formatCurrency(_totalRoomPrice),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Minibar & Dịch vụ
                  const Text('2. Dịch vụ Minibar đã dùng', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Card(
                    child: Column(
                      children: _minibarServices.map((service) {
                        return ListTile(
                          dense: true,
                          title: Text(service['name']),
                          subtitle: Text('${_formatCurrency(service['price'])}/món'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline, size: 20),
                                onPressed: () {
                                  if (service['quantity'] > 0) {
                                    setState(() => service['quantity']--);
                                  }
                                },
                              ),
                              Text(
                                '${service['quantity']}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline, size: 20),
                                onPressed: () {
                                  setState(() => service['quantity']++);
                                },
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. Phụ phí khác
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('3. Phụ phí & Bồi hoàn', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Thêm phụ phí'),
                        onPressed: _showAddSurchargeDialog,
                      ),
                    ],
                  ),
                  if (_surcharges.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Center(
                          child: Text(
                            'Chưa có khoản phụ phí nào',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                          ),
                        ),
                      ),
                    )
                  else
                    Card(
                      child: Column(
                        children: _surcharges.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final sur = entry.value;
                          return ListTile(
                            title: Text(sur['title']),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _formatCurrency(sur['amount']),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                  onPressed: () => setState(() => _surcharges.removeAt(idx)),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // 5. Phương thức thanh toán
                  const Text('4. Phương thức thanh toán', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: DropdownButtonFormField<String>(
                        initialValue: _paymentMethod,
                        decoration: const InputDecoration(border: InputBorder.none),
                        items: const [
                          DropdownMenuItem(value: 'CASH', child: Text('💵 Tiền mặt')),
                          DropdownMenuItem(value: 'BANK_TRANSFER', child: Text('💳 Chuyển khoản ngân hàng')),
                          DropdownMenuItem(value: 'CREDIT_CARD', child: Text('💳 Thẻ tín dụng (POS)')),
                        ],
                        onChanged: (val) => setState(() => _paymentMethod = val ?? 'CASH'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _noteController,
                    decoration: InputDecoration(
                      labelText: 'Ghi chú hóa đơn (Tùy chọn)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 6. Tổng kết tiền thanh toán & Nút Checkout
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade300),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Tổng tiền cần thanh toán:', style: TextStyle(fontSize: 15)),
                            Text(
                              _formatCurrency(_grandTotal),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade900,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.check_circle),
                      label: Text(
                        _isSubmitting ? 'Đang hoàn tất...' : 'XÁC NHẬN TRẢ PHÒNG & XUẤT HÓA ĐƠN',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: _isSubmitting ? null : _confirmCheckout,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
