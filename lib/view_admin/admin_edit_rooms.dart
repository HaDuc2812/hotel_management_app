import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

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

  String _status = 'AVAILABLE';
  String? _selectedRoomTypeId;
  String? _roomId;
  List<Map<String, dynamic>> _roomTypes = [];
  bool _isLoadingTypes = true;
  bool _isInit = true;
  bool _isSubmitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final room = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

      if (room != null) {
        _roomId = (room['_id'] ?? room['RoomID'])?.toString();
        _roomNumberCtrl.text = room['RoomNumber']?.toString() ?? '';
        _priceCtrl.text = room['Price']?.toString() ?? '';
        _descCtrl.text = room['Description'] ?? '';
        _status = (room['Status'] ?? 'AVAILABLE').toString().toUpperCase();
        _selectedRoomTypeId = (room['RoomTypeID'] ?? room['roomTypeId'])?.toString();
      }
      _fetchRoomTypes();
      _isInit = false;
    }
  }

  void _fetchRoomTypes() async {
    final result = await AdminService.getRoomTypes();
    if (!mounted) return;

    if (result['success'] == true) {
      final List list = result['data'] ?? [];
      setState(() {
        _roomTypes = list.map((e) => e as Map<String, dynamic>).toList();
        if (_selectedRoomTypeId == null && _roomTypes.isNotEmpty) {
          _selectedRoomTypeId = _roomTypes[0]['_id'];
        }
        _isLoadingTypes = false;
      });
    } else {
      setState(() => _isLoadingTypes = false);
    }
  }

  void _submitUpdateRoom() async {
    if (_formKey.currentState!.validate() && _roomId != null) {
      setState(() => _isSubmitting = true);

      final result = await AdminService.updateRoom(
        id: _roomId!,
        roomNumber: _roomNumberCtrl.text.trim(),
        roomTypeId: _selectedRoomTypeId,
        price: double.tryParse(_priceCtrl.text) ?? 0.0,
        status: _status,
        description: _descCtrl.text.trim(),
      );

      setState(() => _isSubmitting = false);

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cập nhật phòng thành công!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Reload
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Cập nhật thất bại!'),
            backgroundColor: Colors.red,
          ),
        );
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
      body: _isLoadingTypes
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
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

                    DropdownButtonFormField<String>(
                      initialValue: _selectedRoomTypeId,
                      decoration: const InputDecoration(
                        labelText: 'Loại phòng',
                        border: OutlineInputBorder(),
                      ),
                      items: _roomTypes.map((rt) {
                        return DropdownMenuItem<String>(
                          value: rt['_id'],
                          child: Text('${rt['typeName']} (${rt['basePrice']}đ)'),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedRoomTypeId = val),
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
                      initialValue: _status,
                      decoration: const InputDecoration(
                        labelText: 'Trạng thái phòng',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'AVAILABLE', child: Text('Còn trống (Available)')),
                        DropdownMenuItem(value: 'OCCUPIED', child: Text('Đang có khách (Occupied)')),
                        DropdownMenuItem(value: 'CLEANING', child: Text('Đang dọn dẹp (Cleaning)')),
                        DropdownMenuItem(value: 'MAINTENANCE', child: Text('Bảo trì (Maintenance)')),
                      ],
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
                            : const Text('Lưu thay đổi'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
