import 'package:flutter/material.dart';
import '../services/admin_service.dart';

class AdminRoomTypesScreen extends StatefulWidget {
  const AdminRoomTypesScreen({super.key});

  @override
  State<AdminRoomTypesScreen> createState() => _AdminRoomTypesScreenState();
}

class _AdminRoomTypesScreenState extends State<AdminRoomTypesScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _roomTypes = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchRoomTypes();
  }

  Future<void> _fetchRoomTypes() async {
    setState(() => _isLoading = true);
    final result = await AdminService.getRoomTypes();
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        final List list = result['data'] ?? [];
        _roomTypes = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Lỗi khi tải danh sách hạng phòng!'),
            backgroundColor: Colors.red,
          ),
        );
      }
    });
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0₫';
    final num val =
        amount is num ? amount : (num.tryParse(amount.toString()) ?? 0);
    final formatted = val.toInt().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return '$formatted₫';
  }

  void _showAddOrEditDialog([Map<String, dynamic>? item]) {
    final isEdit = item != null;
    final nameCtrl = TextEditingController(text: isEdit ? item['typeName'] : '');
    final priceCtrl = TextEditingController(
        text: isEdit ? (item['basePrice'] ?? '').toString() : '');
    final capCtrl = TextEditingController(
        text: isEdit ? (item['capacity'] ?? 2).toString() : '2');
    final descCtrl =
        TextEditingController(text: isEdit ? (item['description'] ?? '') : '');
    final imgCtrl =
        TextEditingController(text: isEdit ? (item['imageUrl'] ?? '') : '');

    final formKey = GlobalKey<FormState>();
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                Icon(
                  isEdit ? Icons.edit_note : Icons.add_home_work_outlined,
                  color: Colors.blue.shade800,
                ),
                const SizedBox(width: 8),
                Text(
                  isEdit ? 'Sửa Hạng Phòng' : 'Thêm Hạng Phòng Mới',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
            content: SizedBox(
              width: 480,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Mẫu gợi ý nhanh nếu tạo mới
                      if (!isEdit) ...[
                        const Text(
                          'Mẫu hạng phòng chuẩn gợi ý:',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            ActionChip(
                              label: const Text('Standard Đơn (2 người)', style: TextStyle(fontSize: 11)),
                              backgroundColor: Colors.blue.shade50,
                              onPressed: () {
                                setDialogState(() {
                                  nameCtrl.text = 'Phòng Standard Giường Đơn';
                                  priceCtrl.text = '450000';
                                  capCtrl.text = '2';
                                  descCtrl.text = 'Phòng tiêu chuẩn 1 giường đơn, tiện nghi cơ bản đầy đủ';
                                });
                              },
                            ),
                            ActionChip(
                              label: const Text('Standard Đôi (4 người)', style: TextStyle(fontSize: 11)),
                              backgroundColor: Colors.blue.shade50,
                              onPressed: () {
                                setDialogState(() {
                                  nameCtrl.text = 'Phòng Standard Giường Đôi';
                                  priceCtrl.text = '650000';
                                  capCtrl.text = '4';
                                  descCtrl.text = 'Phòng tiêu chuẩn 1 giường đôi lớn, ban công thoáng mát';
                                });
                              },
                            ),
                            ActionChip(
                              label: const Text('Deluxe (6 người)', style: TextStyle(fontSize: 11)),
                              backgroundColor: Colors.purple.shade50,
                              onPressed: () {
                                setDialogState(() {
                                  nameCtrl.text = 'Phòng Deluxe Gia Đình';
                                  priceCtrl.text = '1200000';
                                  capCtrl.text = '6';
                                  descCtrl.text = 'Phòng Deluxe sang trọng, minibar, ban công view đẹp';
                                });
                              },
                            ),
                            ActionChip(
                              label: const Text('Suite VIP (8 người)', style: TextStyle(fontSize: 11)),
                              backgroundColor: Colors.amber.shade50,
                              onPressed: () {
                                setDialogState(() {
                                  nameCtrl.text = 'Phòng Suite VIP Hoàng Gia';
                                  priceCtrl.text = '2800000';
                                  capCtrl.text = '8';
                                  descCtrl.text = 'Phòng Suite cao cấp, bồn tắm massage, TV 75 inch, minibar';
                                });
                              },
                            ),
                            ActionChip(
                              label: const Text('Duplex / Tổng Thống (10 người)', style: TextStyle(fontSize: 11)),
                              backgroundColor: Colors.amber.shade100,
                              onPressed: () {
                                setDialogState(() {
                                  nameCtrl.text = 'Căn hộ Duplex Tổng Thống';
                                  priceCtrl.text = '7000000';
                                  capCtrl.text = '10';
                                  descCtrl.text = 'Căn hộ thông tầng siêu VIP, rạp phim TV 85 inch, bồn sục massage, view toàn cảnh';
                                });
                              },
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                      ],

                      // Tên hạng phòng
                      TextFormField(
                        controller: nameCtrl,
                        decoration: InputDecoration(
                          labelText: 'Tên Hạng Phòng *',
                          hintText: 'VD: Standard Đơn, Standard Đôi, Deluxe, Suite VIP...',
                          prefixIcon: const Icon(Icons.meeting_room_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Vui lòng nhập tên hạng phòng' : null,
                      ),
                      const SizedBox(height: 12),

                      // Giá cơ bản & Sức chứa
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: priceCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Giá cơ bản (VNĐ) *',
                                hintText: 'VD: 800000',
                                prefixIcon: const Icon(Icons.attach_money),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Nhập giá';
                                if (num.tryParse(v.trim()) == null) return 'Giá số';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<int>(
                              initialValue: int.tryParse(capCtrl.text) != null && int.parse(capCtrl.text) >= 1 && int.parse(capCtrl.text) <= 10
                                  ? int.parse(capCtrl.text)
                                  : 2,
                              decoration: InputDecoration(
                                labelText: 'Sức chứa tối đa *',
                                prefixIcon: const Icon(Icons.people_outline),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              items: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                                  .map((e) => DropdownMenuItem(
                                        value: e,
                                        child: Text('$e khách'),
                                      ))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  capCtrl.text = val.toString();
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '💡 Gợi ý: Standard Đơn (max 2), Standard Đôi (max 4), Deluxe (max 6), VIP/Duplex (max 7-10)',
                        style: TextStyle(fontSize: 11, color: Colors.blueGrey, fontStyle: FontStyle.italic),
                      ),
                      const SizedBox(height: 12),

                      // Link ảnh
                      TextFormField(
                        controller: imgCtrl,
                        decoration: InputDecoration(
                          labelText: 'URL Ảnh đại diện (Tùy chọn)',
                          hintText: 'https://...',
                          prefixIcon: const Icon(Icons.image_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Mô tả
                      TextFormField(
                        controller: descCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Mô tả tiện ích / Đặc điểm',
                          hintText: 'VD: Giường King size, ban công ngắm biển, bồn tắm nằm...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                child: const Text('Hủy'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade800,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        final messenger = ScaffoldMessenger.of(context);
                        final navigator = Navigator.of(ctx);
                        setDialogState(() => isSubmitting = true);

                        Map<String, dynamic> res;
                        if (isEdit) {
                          res = await AdminService.updateRoomType(
                            id: item['_id'],
                            typeName: nameCtrl.text.trim(),
                            basePrice: num.parse(priceCtrl.text.trim()),
                            capacity: int.tryParse(capCtrl.text.trim()) ?? 2,
                            description: descCtrl.text.trim(),
                            imageUrl: imgCtrl.text.trim(),
                          );
                        } else {
                          res = await AdminService.createRoomType(
                            typeName: nameCtrl.text.trim(),
                            basePrice: num.parse(priceCtrl.text.trim()),
                            capacity: int.tryParse(capCtrl.text.trim()) ?? 2,
                            description: descCtrl.text.trim(),
                            imageUrl: imgCtrl.text.trim(),
                          );
                        }

                        if (!mounted) return;
                        setDialogState(() => isSubmitting = false);

                        if (res['success'] == true) {
                          navigator.pop();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(res['message'] ?? 'Thao tác thành công!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          _fetchRoomTypes();
                        } else {
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(res['message'] ?? 'Đã xảy ra lỗi!'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Text(isEdit ? 'Lưu Thay Đổi' : 'Tạo Mới'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDelete(Map<String, dynamic> item) async {
    final roomCount = item['roomCount'] ?? 0;
    if (roomCount > 0) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange),
              SizedBox(width: 8),
              Text('Không thể xóa!'),
            ],
          ),
          content: Text(
            'Hạng phòng "${item['typeName']}" hiện đang có $roomCount phòng trực thuộc trong khách sạn. Bạn cần chuyển hoặc xóa các phòng này trước khi xóa hạng phòng.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Đã hiểu'),
            ),
          ],
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.delete_forever, color: Colors.red),
            SizedBox(width: 8),
            Text('Xác nhận xóa'),
          ],
        ),
        content: Text('Bạn có chắc chắn muốn xóa Hạng phòng "${item['typeName']}" không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final res = await AdminService.deleteRoomType(item['_id']);
    if (!mounted) return;

    if (res['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? 'Đã xóa hạng phòng!'), backgroundColor: Colors.green),
      );
      _fetchRoomTypes();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? 'Không thể xóa hạng phòng!'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _roomTypes.where((rt) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase().trim();
      final name = (rt['typeName'] ?? '').toString().toLowerCase();
      final desc = (rt['description'] ?? '').toString().toLowerCase();
      return name.contains(q) || desc.contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản Lý Hạng Phòng'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
            onPressed: _fetchRoomTypes,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddOrEditDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Thêm Hạng Phòng', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Thanh tìm kiếm
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Tìm kiếm theo tên hạng phòng, tiện ích...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => setState(() => _searchQuery = ''),
                            )
                          : null,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v),
                  ),
                ),

                // Danh sách Hạng phòng
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.category_outlined, size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              Text(
                                _searchQuery.isEmpty
                                    ? 'Chưa có hạng phòng nào trong hệ thống.'
                                    : 'Không tìm thấy hạng phòng phù hợp.',
                                style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            final name = item['typeName'] ?? 'Hạng phòng';
                            final price = item['basePrice'] ?? 0;
                            final capacity = item['capacity'] ?? 2;
                            final desc = item['description'] ?? '';
                            final roomCount = item['roomCount'] ?? 0;
                            final imgUrl = (item['imageUrl'] != null && item['imageUrl'].toString().isNotEmpty)
                                ? item['imageUrl'].toString()
                                : 'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=400&q=80';

                            return Card(
                              margin: const EdgeInsets.only(bottom: 14),
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header Ảnh + Badge Số lượng phòng
                                  Stack(
                                    children: [
                                      Image.network(
                                        imgUrl,
                                        height: 120,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          height: 120,
                                          color: Colors.blue.shade50,
                                          child: Icon(Icons.hotel, size: 48, color: Colors.blue.shade300),
                                        ),
                                      ),
                                      Positioned(
                                        top: 10,
                                        right: 10,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withAlpha(180),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.meeting_room, size: 14, color: Colors.white),
                                              const SizedBox(width: 4),
                                              Text(
                                                '$roomCount phòng',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Nội dung chi tiết
                                  Padding(
                                    padding: const EdgeInsets.all(14.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                name,
                                                style: const TextStyle(
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              _formatCurrency(price),
                                              style: TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.blue.shade800,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Icon(Icons.people_alt_outlined, size: 16, color: Colors.grey.shade600),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Tối đa $capacity người lớn',
                                              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                                            ),
                                          ],
                                        ),
                                        if (desc.toString().isNotEmpty) ...[
                                          const SizedBox(height: 6),
                                          Text(
                                            desc,
                                            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                        const Divider(height: 20),

                                        // Nút Thao tác Sửa / Xóa
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            OutlinedButton.icon(
                                              icon: const Icon(Icons.edit_outlined, size: 16),
                                              label: const Text('Chỉnh sửa'),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: Colors.blue.shade800,
                                                side: BorderSide(color: Colors.blue.shade300),
                                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                              ),
                                              onPressed: () => _showAddOrEditDialog(item),
                                            ),
                                            const SizedBox(width: 8),
                                            OutlinedButton.icon(
                                              icon: const Icon(Icons.delete_outline, size: 16),
                                              label: const Text('Xóa'),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: Colors.red.shade700,
                                                side: BorderSide(color: Colors.red.shade300),
                                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                              ),
                                              onPressed: () => _confirmDelete(item),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
