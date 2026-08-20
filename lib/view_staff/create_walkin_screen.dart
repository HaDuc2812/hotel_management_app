import 'package:flutter/material.dart';
import '../../services/staff_service.dart';

class CreateWalkInScreen extends StatefulWidget {
  const CreateWalkInScreen({super.key});

  @override
  State<CreateWalkInScreen> createState() => _CreateWalkInScreenState();
}

class _CreateWalkInScreenState extends State<CreateWalkInScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cccdController = TextEditingController();
  final _depositController = TextEditingController();
  final _noteController = TextEditingController();

  // State Variables
  String _selectedRoomType = 'ALL';
  String? _selectedRoomId;
  DateTime _checkInDate = DateTime.now();
  DateTime _checkOutDate = DateTime.now().add(const Duration(days: 1));
  String _paymentMethod = 'CASH';
  String _bookingStatus = 'CONFIRMED';
  bool _isLoading = false;
  bool _isLoadingRooms = true;

  List<Map<String, dynamic>> _availableRooms = [];

  @override
  void initState() {
    super.initState();
    _fetchAvailableRooms();
  }

  void _fetchAvailableRooms() async {
    setState(() => _isLoadingRooms = true);

    final res = await StaffService.getRooms(status: 'AVAILABLE');

    if (!mounted) return;

    setState(() {
      if (res['success'] == true && res['data'] is List) {
        final List list = res['data'];
        _availableRooms = list.map((raw) {
          final item = Map<String, dynamic>.from(raw as Map);
          final rt = item['roomTypeId'];
          final roomNumStr = (item['roomNumber'] ?? '').toString();
          int floor = 1;
          if (roomNumStr.isNotEmpty) {
            floor = int.tryParse(roomNumStr[0]) ?? 1;
          }

          return {
            "_id": item['_id']?.toString() ?? '',
            "RoomNumber": roomNumStr,
            "RoomType": rt is Map ? (rt['typeName'] ?? 'Tiêu chuẩn') : 'Tiêu chuẩn',
            "Price": item['price'] ?? 0,
            "Floor": floor,
          };
        }).toList();
      }
      _isLoadingRooms = false;
    });

    // Nhận argument nếu được truyền từ RoomDetail
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && _selectedRoomId == null) {
      if (args is Map) {
        final rId = args['_id']?.toString() ?? args['RoomID']?.toString();
        if (rId != null && _availableRooms.any((r) => r['_id'] == rId)) {
          final target = _availableRooms.firstWhere((r) => r['_id'] == rId);
          setState(() {
            _selectedRoomType = target['RoomType'] ?? 'ALL';
            _selectedRoomId = rId;
            _updatePrice();
          });
        }
      }
    }
  }

  // Lọc danh sách phòng theo loại phòng đã chọn
  List<Map<String, dynamic>> get _filteredRooms {
    if (_selectedRoomType == 'ALL') {
      return _availableRooms;
    }
    return _availableRooms
        .where((r) => r['RoomType'] == _selectedRoomType)
        .toList();
  }

  // Danh sách các loại phòng duy nhất có sẵn
  List<String> get _uniqueRoomTypes {
    final set = <String>{};
    for (var r in _availableRooms) {
      final t = r['RoomType']?.toString();
      if (t != null && t.isNotEmpty) {
        set.add(t);
      }
    }
    return set.toList();
  }

  void _updatePrice() {
    if (_selectedRoomId != null) {
      final room = _availableRooms.firstWhere(
        (r) => r['_id'] == _selectedRoomId,
        orElse: () => {},
      );
      if (room.isNotEmpty) {
        final nights = _checkOutDate.difference(_checkInDate).inDays;
        final total = (room['Price'] as num? ?? 0) * (nights > 0 ? nights : 1);
        _depositController.text = total.toInt().toString();
      }
    }
  }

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

  void _submitWalkInBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRoomId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn phòng cho khách!')),
      );
      return;
    }

    final selectedRoom = _availableRooms.firstWhere(
      (r) => r['_id'] == _selectedRoomId,
      orElse: () => {},
    );
    if (selectedRoom.isEmpty) return;

    final nights = _checkOutDate.difference(_checkInDate).inDays;
    final totalAmount = (selectedRoom['Price'] as num? ?? 0) * (nights > 0 ? nights : 1);
    final depositAmount = num.tryParse(_depositController.text.trim()) ?? totalAmount;

    setState(() => _isLoading = true);

    final result = await StaffService.createWalkinBooking(
      roomId: _selectedRoomId!,
      customerName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      identityCard: _cccdController.text.trim(),
      checkInDate: _checkInDate.toIso8601String(),
      checkOutDate: _checkOutDate.toIso8601String(),
      totalAmount: totalAmount,
      depositAmount: depositAmount,
      paymentMethod: _paymentMethod,
      note: _noteController.text.trim(),
      status: _bookingStatus,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tạo đơn & Check-in thành công cho Phòng ${selectedRoom['RoomNumber']}!'),
          backgroundColor: Colors.green.shade700,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Tạo đơn thất bại!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _selectCheckInDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkInDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() {
        _checkInDate = picked;
        if (_checkOutDate.isBefore(_checkInDate) || _checkOutDate.isAtSameMomentAs(_checkInDate)) {
          _checkOutDate = _checkInDate.add(const Duration(days: 1));
        }
        _updatePrice();
      });
    }
  }

  Future<void> _selectCheckOutDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkOutDate,
      firstDate: _checkInDate.add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() {
        _checkOutDate = picked;
        _updatePrice();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final nights = _checkOutDate.difference(_checkInDate).inDays;
    final filtered = _filteredRooms;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo Đơn Walk-in (Khách Tại Quầy)'),
      ),
      body: _isLoadingRooms
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Chọn phòng trống
                    const Text(
                      '1. Chọn loại phòng & phòng nhận trực tiếp',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    if (_availableRooms.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, color: Colors.red),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Hiện tại không có phòng nào còn trống!',
                                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      // DROPDOWN 1: CHỌN LOẠI PHÒNG (ROOM TYPE)
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _selectedRoomType,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          labelText: 'Lọc theo Hạng phòng',
                          prefixIcon: const Icon(Icons.category_outlined),
                          filled: true,
                          fillColor: Colors.blue.shade50.withAlpha(80),
                        ),
                        items: [
                          DropdownMenuItem<String>(
                            value: 'ALL',
                            child: Text(
                              '-- Tất cả hạng phòng (${_availableRooms.length} phòng trống) --',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          ..._uniqueRoomTypes.map((type) {
                            final count = _availableRooms.where((r) => r['RoomType'] == type).length;
                            return DropdownMenuItem<String>(
                              value: type,
                              child: Text(
                                '$type ($count phòng trống)',
                                style: const TextStyle(fontSize: 13),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedRoomType = val ?? 'ALL';
                            _selectedRoomId = null;
                          });
                        },
                      ),
                      const SizedBox(height: 10),

                      // DROPDOWN 2: CHỌN PHÒNG CỤ THỂ
                      DropdownButtonFormField<String>(
                        key: ValueKey('room_select_$_selectedRoomType'),
                        isExpanded: true,
                        initialValue: _selectedRoomId,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          labelText: 'Chọn số phòng khả dụng *',
                          prefixIcon: const Icon(Icons.meeting_room),
                          hintText: filtered.isEmpty ? 'Không còn phòng trống' : 'Chọn số phòng...',
                        ),
                        items: filtered.map((r) {
                          return DropdownMenuItem<String>(
                            value: r['_id'],
                            child: Text(
                              'Phòng ${r['RoomNumber']} (Tầng ${r['Floor']}) - ${r['RoomType']} • ${_formatCurrency(r['Price'])}/đêm',
                              style: const TextStyle(fontSize: 12.5),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedRoomId = val;
                            _updatePrice();
                          });
                        },
                        validator: (val) => val == null ? 'Vui lòng chọn phòng' : null,
                      ),
                    ],
                    const SizedBox(height: 16),

                    // 2. Thời gian lưu trú
                    const Text(
                      '2. Thời gian lưu trú',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: _selectCheckInDate,
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Ngày nhận',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                prefixIcon: const Icon(Icons.calendar_today, size: 18),
                              ),
                              child: Text(
                                '${_checkInDate.day}/${_checkInDate.month}/${_checkInDate.year}',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: _selectCheckOutDate,
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Ngày trả',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                prefixIcon: const Icon(Icons.calendar_month, size: 18),
                              ),
                              child: Text(
                                '${_checkOutDate.day}/${_checkOutDate.month}/${_checkOutDate.year}',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6.0, left: 4.0),
                      child: Text(
                        'Tổng số đêm lưu trú: ${nights > 0 ? nights : 1} đêm',
                        style: TextStyle(fontSize: 12, color: Colors.blue.shade700, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3. Thông tin khách hàng
                    const Text(
                      '3. Thông tin khách hàng',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Họ và tên khách *',
                        prefixIcon: const Icon(Icons.person),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Nhập họ tên khách' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Số điện thoại liên hệ *',
                        prefixIcon: const Icon(Icons.phone),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Nhập số điện thoại' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _cccdController,
                      decoration: InputDecoration(
                        labelText: 'CCCD / Hộ chiếu (Tùy chọn)',
                        prefixIcon: const Icon(Icons.badge_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 4. Thanh toán & Ghi chú
                    const Text(
                      '4. Thanh toán & Ghi chú',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _depositController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Số tiền thanh toán (VNĐ)',
                              prefixIcon: const Icon(Icons.payments_outlined),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _paymentMethod,
                            decoration: InputDecoration(
                              labelText: 'Hình thức',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'CASH',
                                child: Text('Tiền mặt', overflow: TextOverflow.ellipsis),
                              ),
                              DropdownMenuItem(
                                value: 'BANK_TRANSFER',
                                child: Text('Chuyển khoản', overflow: TextOverflow.ellipsis),
                              ),
                              DropdownMenuItem(
                                value: 'CREDIT_CARD',
                                child: Text('Thẻ Visa/Master', overflow: TextOverflow.ellipsis),
                              ),
                            ],
                            onChanged: (val) => setState(() => _paymentMethod = val ?? 'CASH'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _noteController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Ghi chú thêm (Ví dụ: khách cần thêm chăn, nhận phòng sớm...)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 5. Trạng thái nhận phòng
                    const Text(
                      '5. Trạng thái đặt phòng',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _bookingStatus,
                      decoration: InputDecoration(
                        labelText: 'Trạng thái sau khi tạo đơn *',
                        prefixIcon: const Icon(Icons.fact_check_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'CONFIRMED',
                          child: Text(
                            '📋 Đã xác nhận (Khách đặt giữ phòng trước, chưa nhận phòng)',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'CHECKED_IN',
                          child: Text(
                            '🔑 Đang ở (Khách nhận phòng vào ở ngay lập tức)',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                      onChanged: (val) => setState(() => _bookingStatus = val ?? 'CONFIRMED'),
                    ),
                    const SizedBox(height: 24),

                    // Nút bấm hoàn tất
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Icon(Icons.check_circle),
                        label: Text(
                          _isLoading ? 'Đang xử lý...' : 'XÁC NHẬN NHẬN PHÒNG NGAY',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: _isLoading ? null : _submitWalkInBooking,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
