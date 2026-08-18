import 'package:flutter/material.dart';

class AdminEditRoomScreen extends StatefulWidget {
  const AdminEditRoomScreen({super.key});

  @override
  State<AdminEditRoomScreen> createState() => _AdminEditRoomScreenState();
}

class _AdminEditRoomScreenState extends State<AdminEditRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _roomNumberCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String _status = 'Available';
  int _selectedRoomTypeID = 1;
  int? _roomID;
  bool _isInit = true;
  bool _isSubmitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      // Đọc thông tin phòng truyền từ danh sách sang
      final room =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

      if (room != null) {
        _roomID = room['RoomID'];
        _roomNumberCtrl.text = room['RoomNumber']?.toString() ?? '';
        _priceCtrl.text = room['Price']?.toString() ?? '';
        _descCtrl.text = room['Description'] ?? '';
        _status = room['Status'] ?? 'Available';
        _selectedRoomTypeID = room['FK_RoomTypeID'] ?? 1;
      }
      _isInit = false;
    }
  }

  void _submitUpdateRoom() async {
    if (_formKey.currentState!.validate() && _roomID != null) {
      setState(() => _isSubmitting = true);

      final payload = {
        "RoomNumber": _roomNumberCtrl.text.trim(),
        "FK_RoomTypeID": _selectedRoomTypeID,
        "Price": double.tryParse(_priceCtrl.text) ?? 0.0,
        "Status": _status,
        "Description": _descCtrl.text.trim(),
      };

      // TODO: BACKEND - Call API: PUT /api/v1/admin/rooms/$_roomID
      // Payload: payload

      await Future.delayed(const Duration(milliseconds: 500));
      setState(() => _isSubmitting = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật phòng thành công!')),
        );
        Navigator.pop(context, true); // Trả về true để danh sách tự reload
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chỉnh sửa phòng ${_roomNumberCtrl.text}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _roomNumberCtrl,
                decoration: const InputDecoration(
                  labelText: 'Số phòng',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Vui lòng nhập số phòng'
                    : null,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<int>(
                value: _selectedRoomTypeID,
                decoration: const InputDecoration(
                  labelText: 'Loại phòng',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Standard')),
                  DropdownMenuItem(value: 2, child: Text('Deluxe')),
                  DropdownMenuItem(value: 3, child: Text('VIP Suite')),
                ],
                onChanged: (val) => setState(() => _selectedRoomTypeID = val!),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Giá thuê / đêm (VNĐ)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Vui lòng nhập giá'
                    : null,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Trạng thái',
                  border: OutlineInputBorder(),
                ),
                items: ['Available', 'Occupied', 'Maintenance']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => setState(() => _status = val!),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Mô tả chi tiết phòng',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitUpdateRoom,
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Lưu cập nhật'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
