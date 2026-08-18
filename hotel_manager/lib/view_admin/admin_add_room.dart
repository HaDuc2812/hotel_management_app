import 'package:flutter/material.dart';

class AdminAddRoomScreen extends StatefulWidget {
  const AdminAddRoomScreen({super.key});

  @override
  State<AdminAddRoomScreen> createState() => _AdminAddRoomScreenState();
}

class _AdminAddRoomScreenState extends State<AdminAddRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _roomNumberCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String _status = 'Available';
  int _selectedRoomTypeID = 1;
  bool _isSubmitting = false;

  void _submitAddRoom() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSubmitting = true);

      final payload = {
        "RoomNumber": _roomNumberCtrl.text.trim(),
        "FK_RoomTypeID": _selectedRoomTypeID,
        "Price": double.tryParse(_priceCtrl.text) ?? 0.0,
        "Status": _status,
        "Description": _descCtrl.text.trim(),
      };

      // TODO: BACKEND - Call API: POST /api/v1/admin/rooms
      // Payload: payload

      await Future.delayed(const Duration(milliseconds: 500));
      setState(() => _isSubmitting = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thêm phòng mới thành công!')),
        );
        Navigator.pop(context, true); // Trả về true để reload danh sách phòng
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm phòng mới'),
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
                  labelText: 'Số phòng (ví dụ: 101)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Vui lòng nhập số phòng'
                    : null,
              ),
              const SizedBox(height: 16),

              // TODO: BACKEND - Dynamic load room types list via API: GET /api/v1/admin/room-types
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
                  labelText: 'Trạng thái ban đầu',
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
                  onPressed: _isSubmitting ? null : _submitAddRoom,
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Tạo phòng'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
