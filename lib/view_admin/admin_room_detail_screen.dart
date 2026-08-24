import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

class AdminRoomDetailScreen extends StatefulWidget {
  const AdminRoomDetailScreen({super.key});

  @override
  State<AdminRoomDetailScreen> createState() => _AdminRoomDetailScreenState();
}

class _AdminRoomDetailScreenState extends State<AdminRoomDetailScreen> {
  Map<String, dynamic>? _room;
  bool _isLoading = false;
  bool _isInit = true;
  String _selectedStatus = 'AVAILABLE';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic>) {
        _room = args;
        _selectedStatus = _room!['Status'] ?? 'AVAILABLE';
        _fetchRoomDetail(_room!['_id'] ?? _room!['RoomID']);
      }
      _isInit = false;
    }
  }

  void _fetchRoomDetail(dynamic roomId) async {
    if (roomId == null) return;
    setState(() => _isLoading = true);

    final result = await AdminService.getRoomById(roomId.toString());

    if (!mounted) return;

    if (result['success'] == true) {
      final item = result['data'];
      final roomType = item['roomTypeId'];
      setState(() {
        _room = {
          "_id": item['_id'],
          "RoomID": item['_id'],
          "RoomNumber": item['roomNumber'] ?? '',
          "RoomType": roomType is Map ? (roomType['typeName'] ?? '') : '',
          "RoomTypeID": roomType is Map ? roomType['_id'] : null,
          "Price": item['price'] ?? 0,
          "Status": item['status'] ?? 'AVAILABLE',
          "Description": item['description'] ?? '',
        };
        _selectedStatus = item['status'] ?? 'AVAILABLE';
      });
    }

    setState(() => _isLoading = false);
  }

  void _updateRoomStatus() async {
    if (_room == null) return;
    final roomId = _room!['_id'] ?? _room!['RoomID'];

    final result = await AdminService.updateRoom(
      id: roomId.toString(),
      status: _selectedStatus,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã cập nhật trạng thái phòng ${_room!['RoomNumber']} thành $_selectedStatus'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true); // Reload danh sách
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Cập nhật thất bại'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _deleteRoom() async {
    if (_room == null) return;
    final roomId = _room!['_id'] ?? _room!['RoomID'];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa phòng'),
        content: Text('Bạn có chắc chắn muốn xóa phòng ${_room!['RoomNumber']} không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final result = await AdminService.deleteRoom(roomId.toString());

    if (!mounted) return;

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Đã xóa phòng thành công!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Không thể xóa phòng!'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_room == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chi tiết phòng')),
        body: const Center(child: Text('Không tìm thấy thông tin phòng.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Chi tiết Phòng ${_room?['RoomNumber']}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            tooltip: 'Xóa phòng',
            onPressed: _deleteRoom,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Phòng ${_room?['RoomNumber']}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${_room?['Price']} VNĐ/đêm',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.king_bed),
                            title: const Text('Loại phòng'),
                            subtitle: Text(_room?['RoomType'] ?? 'N/A'),
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.description),
                            title: const Text('Mô tả'),
                            subtitle: Text(
                              _room?['Description'] ?? 'Chưa có mô tả.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cập nhật trạng thái phòng',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedStatus,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'AVAILABLE',
                                child: Text('Còn trống (Available)'),
                              ),
                              DropdownMenuItem(
                                value: 'OCCUPIED',
                                child: Text('Đang có khách (Occupied)'),
                              ),
                              DropdownMenuItem(
                                value: 'CLEANING',
                                child: Text('Đang dọn dẹp (Cleaning)'),
                              ),
                              DropdownMenuItem(
                                value: 'MAINTENANCE',
                                child: Text('Bảo trì (Maintenance)'),
                              ),
                            ],
                            onChanged: (val) =>
                                setState(() => _selectedStatus = val!),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: ElevatedButton(
                              onPressed: _updateRoomStatus,
                              child: const Text('Lưu trạng thái'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
