import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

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

  String _status = 'AVAILABLE';
  String? _selectedRoomTypeId;
  List<Map<String, dynamic>> _roomTypes = [];
  bool _isLoadingTypes = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchRoomTypes();
  }

  void _fetchRoomTypes() async {
    final result = await AdminService.getRoomTypes();
    if (!mounted) return;

    if (result['success'] == true) {
      final List list = result['data'] ?? [];
      setState(() {
        _roomTypes = list.map((e) => e as Map<String, dynamic>).toList();
        if (_roomTypes.isNotEmpty) {
          _selectedRoomTypeId = _roomTypes[0]['_id'];
          _priceCtrl.text = (_roomTypes[0]['basePrice'] ?? 500000).toString();
        }
        _isLoadingTypes = false;
      });
    } else {
      setState(() => _isLoadingTypes = false);
    }
  }

  void _submitAddRoom() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedRoomTypeId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng chọn loại phòng!')),
        );
        return;
      }

      setState(() => _isSubmitting = true);

      final roomNumber = _roomNumberCtrl.text.trim();
      final price = double.tryParse(_priceCtrl.text) ?? 0.0;
      final desc = _descCtrl.text.trim();

      final result = await AdminService.addRoom(
        roomNumber: roomNumber,
        roomTypeId: _selectedRoomTypeId!,
        price: price,
        status: _status,
        description: desc,
      );

      setState(() => _isSubmitting = false);

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thêm phòng mới thành công!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Trả về true để reload danh sách phòng
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Thêm phòng thất bại!'),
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
        title: const Text('Thêm phòng mới'),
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
                        labelText: 'Số phòng (ví dụ: 101, 201)',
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
                      onChanged: (val) {
                        setState(() {
                          _selectedRoomTypeId = val;
                          final selectedType = _roomTypes.firstWhere(
                            (t) => t['_id'] == val,
                            orElse: () => {},
                          );
                          if (selectedType.isNotEmpty) {
                            _priceCtrl.text = (selectedType['basePrice'] ?? 0).toString();
                          }
                        });
                      },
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
                          ? 'Vui lòng nhập giá phòng'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      initialValue: _status,
                      decoration: const InputDecoration(
                        labelText: 'Trạng thái ban đầu',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'AVAILABLE', child: Text('Trống (Available)')),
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
