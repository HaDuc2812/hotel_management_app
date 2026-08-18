import 'package:flutter/material.dart';

class AdminRoomDetailScreen extends StatefulWidget {
  const AdminRoomDetailScreen({super.key});

  @override
  State<AdminRoomDetailScreen> createState() => _AdminRoomDetailScreenState();
}

class _AdminRoomDetailScreenState extends State<AdminRoomDetailScreen> {
  Map<String, dynamic>? _room;
  bool _isLoading = false;
  bool _isInit = true;
  String _selectedStatus = 'Available';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic>) {
        _room = args;
        _selectedStatus = _room!['Status'] ?? 'Available';
        _fetchRoomDetail(_room!['RoomID']);
      }
      _isInit = false;
    }
  }

  void _fetchRoomDetail(dynamic roomId) async {
    setState(() => _isLoading = true);

    // TODO: BACKEND - Call API: GET /api/v1/admin/rooms/$roomId
    await Future.delayed(const Duration(milliseconds: 300));

    setState(() => _isLoading = false);
  }

  void _updateRoomStatus() async {
    if (_room == null) return;

    // TODO: BACKEND - Call API: PUT /api/v1/admin/rooms/${_room!['RoomID']}/status
    // Payload: { "Status": _selectedStatus }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã cập nhật trạng thái phòng ${_room!['RoomNumber']}'),
      ),
    );

    Navigator.pop(
      context,
      true,
    ); // Trả về true để reload danh sách AdminRoomsScreen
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
                            value: _selectedStatus,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Available',
                                child: Text('Còn trống (Available)'),
                              ),
                              DropdownMenuItem(
                                value: 'Occupied',
                                child: Text('Đang có khách (Occupied)'),
                              ),
                              DropdownMenuItem(
                                value: 'Maintenance',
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
