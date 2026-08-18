import 'package:flutter/material.dart';

class CheckoutInvoiceScreen extends StatefulWidget {
  const CheckoutInvoiceScreen({super.key});

  @override
  State<CheckoutInvoiceScreen> createState() => _CheckoutInvoiceScreenState();
}

class _CheckoutInvoiceScreenState extends State<CheckoutInvoiceScreen> {
  // Thông tin phòng & Booking
  String _roomNumber = '102';
  String _customerName = 'Phạm Văn D';
  String _bookingId = 'WK101';
  int _nights = 2;
  double _roomRatePerNight = 500000;

  // Danh sách Dịch vụ Minibar
  final List<Map<String, dynamic>> _minibarServices = [
    {'id': 'S1', 'name': 'Nước khoáng Dasani', 'price': 15000, 'quantity': 0},
    {
      'id': 'S2',
      'name': 'Lon Coca Cola / Pepsi',
      'price': 20000,
      'quantity': 0,
    },
    {'id': 'S3', 'name': 'Mì cốc Omachi', 'price': 25000, 'quantity': 0},
    {'id': 'S4', 'name': 'Bịch Snack / Lay\'s', 'price': 20000, 'quantity': 0},
  ];

  // Danh sách các Khoản Phụ Phí Nhập Tay (Surcharge)
  final List<Map<String, dynamic>> _surcharges = [];

  // Controller để nhập phụ phí mới
  final TextEditingController _surchargeTitleController =
      TextEditingController();
  final TextEditingController _surchargeAmountController =
      TextEditingController();

  String _paymentMethod = 'CASH'; // CASH | BANK_TRANSFER
  bool _isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _roomNumber = args['roomNumber'] ?? _roomNumber;
      _customerName = args['customerName'] ?? _customerName;
      _bookingId = args['bookingId'] ?? _bookingId;
    }
  }

  @override
  void dispose() {
    _surchargeTitleController.dispose();
    _surchargeAmountController.dispose();
    super.dispose();
  }

  // Tính tiền phòng
  double get _totalRoomPrice => _nights * _roomRatePerNight;

  // Tính tiền minibar
  double get _totalServicePrice {
    double total = 0;
    for (var item in _minibarServices) {
      total += (item['price'] as int) * (item['quantity'] as int);
    }
    return total;
  }

  // Tính tổng phụ phí
  double get _totalSurchargePrice {
    double total = 0;
    for (var item in _surcharges) {
      total += (item['amount'] as double);
    }
    return total;
  }

  // Tổng cộng hóa đơn
  double get _grandTotal =>
      _totalRoomPrice + _totalServicePrice + _totalSurchargePrice;

  // Thêm khoản phụ phí vào danh sách
  void _addSurcharge() {
    final title = _surchargeTitleController.text.trim();
    final amountText = _surchargeAmountController.text.trim();

    if (title.isEmpty || amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập đầy đủ tên phụ phí và số tiền!'),
        ),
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

    Navigator.pop(context); // Đóng dialog nhập phụ phí
  }

  // Dialog nhập phụ phí mới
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
                hintText: 'VD: Làm vỡ ly, Check-out trễ 2h...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _surchargeAmountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Số tiền (VNĐ)',
                hintText: 'VD: 100000',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: _addSurcharge,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade800,
            ),
            child: const Text('Thêm vào hóa đơn'),
          ),
        ],
      ),
    );
  }

  /*
  ===========================================================================
  TODO: BACKEND INTEGRATION - EXECUTE CHECKOUT & GENERATE FINAL BILL
  ===========================================================================
  API Endpoint: POST /api/v1/staff/bookings/{bookingId}/checkout
  Headers: { "Content-Type": "application/json", "Authorization": "Bearer <JWT_TOKEN>" }

  Request Body Payload:
  {
    "bookingId": "WK101",
    "roomNumber": "102",
    "roomPriceTotal": 1000000,
    "servicesTotal": 40000,
    "surchargesTotal": 100000,
    "grandTotal": 1140000,
    "paymentMethod": "CASH",
    "usedServices": [
      { "serviceId": "S1", "quantity": 2, "subTotal": 30000 }
    ],
    "surcharges": [
      { "title": "Check-out muộn 1h", "amount": 100000 }
    ]
  }
  ===========================================================================
  */
  void _processCheckout() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() => _isLoading = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Thanh toán thành công Phòng $_roomNumber. Đã xuất hóa đơn!',
        ),
        backgroundColor: Colors.green.shade700,
      ),
    );

    Navigator.popUntil(context, ModalRoute.withName('/staff/dashboard'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Xác nhận & Xuất hóa đơn - P.$_roomNumber'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Thông tin khách & phòng
            _buildCustomerInfoCard(),
            const SizedBox(height: 16),

            // 2. Chi tiết Tiền phòng
            _buildRoomPriceCard(),
            const SizedBox(height: 16),

            // 3. Minibar & Dịch vụ
            const Text(
              'Dịch vụ Minibar',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildServicesList(),
            const SizedBox(height: 16),

            // 4. Các khoản Phụ phí (Surcharge) - Nhập tay
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Các khoản phụ phí phát sinh',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.add_circle, color: Colors.blue),
                  label: const Text('Thêm phụ phí'),
                  onPressed: _showAddSurchargeDialog,
                ),
              ],
            ),
            _buildSurchargesList(),
            const SizedBox(height: 16),

            // 5. Phương thức thanh toán
            const Text(
              'Phương thức thanh toán',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildPaymentMethodSelector(),
            const SizedBox(height: 20),

            // 6. Bảng tổng tiền
            _buildInvoiceSummary(),
            const SizedBox(height: 24),

            // 7. Nút Xuất Hóa Đơn
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: _isLoading
                    ? const SizedBox()
                    : const Icon(Icons.print_rounded, size: 22),
                label: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Hoàn tất Thanh toán & Xuất Hóa đơn',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _isLoading ? null : _processCheckout,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerInfoCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Khách hàng: $_customerName',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Mã đơn: $_bookingId | Phòng: $_roomNumber',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
              ),
            ],
          ),
          Chip(
            label: Text('$_nights đêm'),
            backgroundColor: Colors.blue.shade100,
          ),
        ],
      ),
    );
  }

  Widget _buildRoomPriceCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tiền phòng cố định',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_formatCurrency(_roomRatePerNight)} x $_nights đêm',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            Text(
              _formatCurrency(_totalRoomPrice),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesList() {
    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _minibarServices.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (ctx, i) {
          final item = _minibarServices[i];
          final qty = item['quantity'] as int;

          return ListTile(
            dense: true,
            title: Text(
              item['name'],
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(_formatCurrency((item['price'] as int).toDouble())),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.remove_circle_outline,
                    color: Colors.red,
                  ),
                  onPressed: qty > 0
                      ? () => setState(() => item['quantity'] = qty - 1)
                      : null,
                ),
                Text(
                  '$qty',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.green,
                  ),
                  onPressed: () => setState(() => item['quantity'] = qty + 1),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSurchargesList() {
    if (_surcharges.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Center(
            child: Text(
              'Chưa có khoản phụ phí nào. Bấm "Thêm phụ phí" nếu cần.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
        ),
      );
    }

    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _surcharges.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (ctx, i) {
          final item = _surcharges[i];
          return ListTile(
            dense: true,
            title: Text(
              item['title'],
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatCurrency(item['amount']),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() => _surcharges.removeAt(i));
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentMethodSelector() {
    return Row(
      children: [
        Expanded(
          child: ChoiceChip(
            label: const Center(child: Text('Tiền mặt')),
            selected: _paymentMethod == 'CASH',
            selectedColor: Colors.blue.shade100,
            onSelected: (val) {
              if (val) setState(() => _paymentMethod = 'CASH');
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ChoiceChip(
            label: const Center(child: Text('Chuyển khoản QR')),
            selected: _paymentMethod == 'BANK_TRANSFER',
            selectedColor: Colors.blue.shade100,
            onSelected: (val) {
              if (val) setState(() => _paymentMethod = 'BANK_TRANSFER');
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tiền phòng:'),
              Text(_formatCurrency(_totalRoomPrice)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Dịch vụ minibar:'),
              Text(_formatCurrency(_totalServicePrice)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Khoản phụ phí:'),
              Text(
                _formatCurrency(_totalSurchargePrice),
                style: const TextStyle(color: Colors.orange),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TỔNG CỘNG HÓA ĐƠN:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              Text(
                _formatCurrency(_grandTotal),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.red.shade800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatCurrency(double amount) {
    return '${amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')} VNĐ';
  }
}
