import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

class AdminAddRoomScreen extends StatefulWidget {
  const AdminAddRoomScreen({super.key});

  @override
  State<AdminAddRoomScreen> createState() => _AdminAddRoomScreenState();
}

class _AdminAddRoomScreenState extends State<AdminAddRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _roomNumberCtrl = TextEditingController();
  final TextEditingController _priceCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _imageUrlCtrl = TextEditingController();

  String _status = 'AVAILABLE';
  String? _selectedRoomTypeId;
  List<Map<String, dynamic>> _roomTypes = [];
  bool _isLoadingTypes = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadRoomTypes();
  }

  @override
  void dispose() {
    _roomNumberCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadRoomTypes() async {
    final result = await AdminService.getRoomTypes();
    if (!mounted) return;

    if (result['success'] == true) {
      final List list = result['data'] ?? [];
      final parsedList = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      
      String? defaultId;
      String defaultPrice = '500000';
      String defaultImage = '';

      if (parsedList.isNotEmpty) {
        final first = parsedList[0];
        defaultId = first['_id']?.toString();
        if (first['basePrice'] != null) {
          defaultPrice = first['basePrice'].toString();
        }
        if (first['imageUrl'] != null) {
          defaultImage = first['imageUrl'].toString();
        }
      }

      if (mounted) {
        _priceCtrl.text = defaultPrice;
        if (defaultImage.isNotEmpty) {
          _imageUrlCtrl.text = defaultImage;
        }
        setState(() {
          _roomTypes = parsedList;
          _selectedRoomTypeId = defaultId;
          _isLoadingTypes = false;
        });
      }
    } else {
      if (mounted) {
        setState(() => _isLoadingTypes = false);
      }
    }
  }

  void _submitAddRoom() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRoomTypeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn loại phòng!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final roomNumber = _roomNumberCtrl.text.trim();
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0.0;
    final desc = _descCtrl.text.trim();
    final imageUrl = _imageUrlCtrl.text.trim();

    final result = await AdminService.addRoom(
      roomNumber: roomNumber,
      roomTypeId: _selectedRoomTypeId!,
      price: price,
      status: _status,
      description: desc,
      imageUrl: imageUrl,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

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
                    // Số phòng
                    TextFormField(
                      controller: _roomNumberCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Số phòng * (ví dụ: 101, 201, 312)',
                        hintText: 'Ký tự đầu tiên tương ứng số tầng',
                        prefixIcon: Icon(Icons.meeting_room_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => (value == null || value.trim().isEmpty)
                          ? 'Vui lòng nhập số phòng'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Hạng phòng
                    DropdownButtonFormField<String>(
                      initialValue: _selectedRoomTypeId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Hạng phòng *',
                        prefixIcon: Icon(Icons.king_bed_outlined),
                        border: OutlineInputBorder(),
                      ),
                      items: _roomTypes.map((rt) {
                        final typeName = rt['typeName'] ?? 'Tiêu chuẩn';
                        final basePrice = rt['basePrice'] ?? 0;
                        final id = rt['_id']?.toString();
                        return DropdownMenuItem<String>(
                          value: id,
                          child: Text(
                            '$typeName (${basePrice}₫)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedRoomTypeId = val;
                          final selectedType = _roomTypes.firstWhere(
                            (t) => t['_id']?.toString() == val,
                            orElse: () => {},
                          );
                          if (selectedType.isNotEmpty) {
                            if (selectedType['basePrice'] != null) {
                              _priceCtrl.text = selectedType['basePrice'].toString();
                            }
                            if (selectedType['imageUrl'] != null &&
                                selectedType['imageUrl'].toString().isNotEmpty &&
                                _imageUrlCtrl.text.isEmpty) {
                              _imageUrlCtrl.text = selectedType['imageUrl'].toString();
                            }
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Giá thuê
                    TextFormField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Giá thuê / đêm (VNĐ) *',
                        prefixIcon: Icon(Icons.attach_money),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => (value == null || value.trim().isEmpty)
                          ? 'Vui lòng nhập giá phòng'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Trạng thái ban đầu
                    DropdownButtonFormField<String>(
                      initialValue: _status,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Trạng thái ban đầu *',
                        prefixIcon: Icon(Icons.fact_check_outlined),
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'AVAILABLE', child: Text('🟢 Trống (Available)')),
                        DropdownMenuItem(value: 'OCCUPIED', child: Text('🔴 Đang có khách (Occupied)')),
                        DropdownMenuItem(value: 'CLEANING', child: Text('🟠 Đang dọn dẹp (Cleaning)')),
                        DropdownMenuItem(value: 'MAINTENANCE', child: Text('🟣 Bảo trì (Maintenance)')),
                      ],
                      onChanged: (val) => setState(() => _status = val ?? 'AVAILABLE'),
                    ),
                    const SizedBox(height: 16),

                    // Link Ảnh phòng
                    TextFormField(
                      controller: _imageUrlCtrl,
                      decoration: InputDecoration(
                        labelText: 'URL Ảnh phòng (Tùy chọn)',
                        hintText: 'https://...',
                        prefixIcon: const Icon(Icons.image_outlined),
                        suffixIcon: _imageUrlCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _imageUrlCtrl.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    if (_imageUrlCtrl.text.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          _imageUrlCtrl.text.trim(),
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 60,
                            color: Colors.grey.shade200,
                            alignment: Alignment.center,
                            child: const Text(
                              'URL ảnh không hợp lệ hoặc không tải được',
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // Mô tả chi tiết
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Mô tả chi tiết phòng (Tùy chọn)',
                        hintText: 'VD: Phòng tầng cao view thành phố, cửa sổ đón nắng...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Nút Tạo phòng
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
                            : const Icon(Icons.add_circle_outline),
                        label: Text(
                          _isSubmitting ? 'Đang tạo phòng...' : 'Tạo phòng',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: _isSubmitting ? null : _submitAddRoom,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
