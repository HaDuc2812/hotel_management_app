import 'package:flutter/material.dart';

class CreateWalkInScreen extends StatefulWidget {
  const CreateWalkInScreen({super.key});

  @override
  State<CreateWalkInScreen> createState() => _CreateWalkInScreenState();
}

class _CreateWalkInScreenState extends State<CreateWalkInScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers cho Form Input
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cccdController = TextEditingController();
  final _noteController = TextEditingController();

  // State Variables
  String? _selectedRoomNumber;
  int _guestCount = 1;
  DateTime _checkInDate = DateTime.now();
  DateTime _checkOutDate = DateTime.now().add(const Duration(days: 1));
  bool _isLoading = false;

  // Giả lập danh sách các phòng khả dụng (AVAILABLE) lấy từ hệ thống
  final List<Map<String, String>> _availableRooms = [
    {'number': '101', 'type': 'Phòng Đơn (Single)'},
    {'number': '103', 'type': 'Phòng Đôi (Double)'},
    {'number': '202', 'type': 'Phòng VIP (Suite)'},
    {'number': '301', 'type': 'Phòng Đơn (Single)'},
    {'number': '402', 'type': 'Phòng Gia đình (Family)'},
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // SAFE CASTING: Xử lý an toàn cho cả trường hợp truyền Object Map hoặc String số phòng
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && _selectedRoomNumber == null) {
      if (args is Map<String, dynamic>) {
        // Trường hợp nhận nguyên Object roomData từ StaffRoomDetailScreen
        _selectedRoomNumber = args['number']?.toString();
      } else if (args is String) {
        // Trường hợp chỉ nhận chuỗi số phòng
        _selectedRoomNumber = args;
      }
    }
  }

  /*
  ===========================================================================
  TODO: BACKEND INTEGRATION - CREATE WALK-IN BOOKING API
  ===========================================================================
  API Endpoint: POST /api/v1/staff/bookings/walk-in
  Headers: { 
    "Content-Type": "application/json",
    "Authorization": "Bearer <JWT_TOKEN>" 
  }

  Request Body Payload:
  {
    "roomNumber": "101",
    "customerName": "Nguyen Van A",
    "phone": "0987654321",
    "identityCard": "001099001234",
    "guestCount": 2,
    "checkInDate": "2026-08-18T14:00:00Z",
    "checkOutDate": "2026-08-19T12:00:00Z",
    "note": "Khách yêu cầu thêm 1 gối phụ",
    "createdById": 10 // Staff ID lấy từ JWT
  }

  Expected Success Response (201 Created):
  {
    "statusCode": 201,
    "message": "Walk-in booking created successfully",
    "data": {
      "bookingId": "WK-20260818-101",
      "roomStatus": "OCCUPIED"
    }
  }

  API GET AVAILABLE ROOMS (Optional):
  Endpoint: GET /api/v1/staff/rooms/available
  Response: List<RoomDTO> dùng để load danh sách vào _availableRooms
  ===========================================================================
  */
  void _submitWalkInBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRoomNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn phòng cho khách!')),
      );
      return;
    }

    setState(() => _isLoading = true);

    // TODO [BACKEND]: Gọi service post Walk-in Booking tại đây
    // final response = await BookingService.createWalkIn(...);

    // Giả lập gọi API Backend (Delay 800ms)
    await Future.delayed(const Duration(milliseconds: 800));

    setState(() => _isLoading = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã tạo đơn thành công & Nhận phòng $_selectedRoomNumber!',
        ),
        backgroundColor: Colors.green.shade700,
      ),
    );

    // Điều hướng quay lại Dashboard hoặc Sơ đồ phòng
    Navigator.pop(context);
  }

  // Chọn ngày Check-out
  Future<void> _selectCheckOutDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _checkOutDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _checkOutDate) {
      setState(() {
        _checkOutDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo đơn Walk-in (Khách tại quầy)'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section 1: Chọn phòng
              const Text(
                '1. Chọn Phòng Trống',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedRoomNumber,
                decoration: const InputDecoration(
                  labelText: 'Số phòng *',
                  prefixIcon: Icon(Icons.meeting_room),
                  border: OutlineInputBorder(),
                ),
                hint: const Text('Bấm để chọn phòng trống'),
                items: _availableRooms.map((room) {
                  return DropdownMenuItem<String>(
                    value: room['number'],
                    child: Text('Phòng ${room['number']} - ${room['type']}'),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedRoomNumber = val),
                validator: (val) => val == null ? 'Vui lòng chọn phòng' : null,
              ),
              const SizedBox(height: 20),

              // Section 2: Thông tin hành chính khách hàng
              const Text(
                '2. Thông tin Khách hàng',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Họ và tên khách *',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Nhập họ tên khách'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại *',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Nhập số điện thoại'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cccdController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Số CCCD / Passport *',
                  prefixIcon: Icon(Icons.badge),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Nhập số CCCD/CMND'
                    : null,
              ),
              const SizedBox(height: 20),

              // Section 3: Thời gian & Số lượng
              const Text(
                '3. Thời gian & Số lượng khách',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selectCheckOutDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Ngày trả phòng (Check-out)',
                          prefixIcon: Icon(Icons.calendar_today),
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          '${_checkOutDate.day}/${_checkOutDate.month}/${_checkOutDate.year}',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _guestCount,
                      decoration: const InputDecoration(
                        labelText: 'Số khách',
                        prefixIcon: Icon(Icons.group),
                        border: OutlineInputBorder(),
                      ),
                      items: [1, 2, 3, 4, 5].map((count) {
                        return DropdownMenuItem<int>(
                          value: count,
                          child: Text('$count người'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _guestCount = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú thêm (Gối phụ, trả muộn...)',
                  prefixIcon: Icon(Icons.note),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 28),

              // ButtonSubmit
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: _isLoading
                      ? const SizedBox()
                      : const Icon(Icons.check_circle, size: 22),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Xác nhận Check-in Walk-in',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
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
