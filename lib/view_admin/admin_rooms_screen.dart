import 'package:flutter/material.dart';
import 'package:hotel_manager/view_admin/admin_drawer.dart';
import '../../services/admin_service.dart';

class AdminRoomsScreen extends StatefulWidget {
  const AdminRoomsScreen({super.key});

  @override
  State<AdminRoomsScreen> createState() => _AdminRoomsScreenState();
}

class _AdminRoomsScreenState extends State<AdminRoomsScreen> {
  List<Map<String, dynamic>> _rooms = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRooms();
  }

  void _fetchRooms() async {
    setState(() => _isLoading = true);

    final result = await AdminService.getRooms();

    if (!mounted) return;

    setState(() {
      if (result['success'] == true) {
        final List list = result['data'] ?? [];
        _rooms = list.map((item) {
          final roomType = item['roomTypeId'];
          final roomNumStr = item['roomNumber']?.toString() ?? '';
          int floor = 1;
          if (roomNumStr.isNotEmpty) {
            floor = int.tryParse(roomNumStr[0]) ?? 1;
          }

          return {
            "_id": item['_id'],
            "RoomID": item['_id'],
            "RoomNumber": roomNumStr,
            "Floor": floor,
            "RoomType": roomType is Map
                ? (roomType['typeName'] ?? 'Tiêu chuẩn')
                : 'Tiêu chuẩn',
            "RoomTypeID": roomType is Map ? roomType['_id'] : null,
            "Price": item['price'] ?? 0,
            "Status": (item['status'] ?? 'AVAILABLE').toString().toUpperCase(),
            "Description": item['description'] ?? '',
          };
        }).toList();
      } else {
        _rooms = [];
      }
      _isLoading = false;
    });
  }

  void _navigateToAddRoom() async {
    final isAdded = await Navigator.pushNamed(context, '/admin/rooms/add');
    if (isAdded == true) {
      _fetchRooms();
    }
  }

  // Format tiền tệ
  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0đ';
    final num val =
        amount is num ? amount : (num.tryParse(amount.toString()) ?? 0);
    final formatted = val.toInt().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return '$formattedđ';
  }

  // Lấy màu sắc theo trạng thái phòng
  Color _getStatusColor(String status) {
    switch (status) {
      case 'AVAILABLE':
        return Colors.green;
      case 'OCCUPIED':
        return Colors.red;
      case 'CLEANING':
        return Colors.orange;
      case 'MAINTENANCE':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  // Lấy text hiển thị trạng thái
  String _getStatusText(String status) {
    switch (status) {
      case 'AVAILABLE':
        return 'Trống';
      case 'OCCUPIED':
        return 'Có khách';
      case 'CLEANING':
        return 'Đang dọn';
      case 'MAINTENANCE':
        return 'Bảo trì';
      default:
        return status;
    }
  }

  String _selectedStatus = 'ALL';

  // Lọc danh sách phòng theo tầng & trạng thái
  List<Map<String, dynamic>> _getRoomsByFloor(int? floor) {
    return _rooms.where((r) {
      if (floor != null && r['Floor'] != floor) return false;
      if (_selectedStatus != 'ALL' && r['Status'] != _selectedStatus) return false;
      return true;
    }).toList();
  }

  // Thanh chú thích trạng thái phòng có thể bấm lọc (Interactive Legend)
  Widget _buildStatusLegend() {
    final availCount = _rooms.where((r) => r['Status'] == 'AVAILABLE').length;
    final occCount = _rooms.where((r) => r['Status'] == 'OCCUPIED').length;
    final cleanCount = _rooms.where((r) => r['Status'] == 'CLEANING').length;
    final maintCount = _rooms.where((r) => r['Status'] == 'MAINTENANCE').length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      color: Colors.grey.shade50,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildInteractiveLegendItem(
              'Tất cả (${_rooms.length})',
              'ALL',
              Colors.blue.shade800,
              null,
            ),
            const SizedBox(width: 8),
            _buildInteractiveLegendItem(
              'Trống ($availCount)',
              'AVAILABLE',
              Colors.green.shade700,
              Colors.green.shade700,
            ),
            const SizedBox(width: 8),
            _buildInteractiveLegendItem(
              'Có khách ($occCount)',
              'OCCUPIED',
              Colors.red.shade700,
              Colors.red.shade700,
            ),
            const SizedBox(width: 8),
            _buildInteractiveLegendItem(
              'Đang dọn ($cleanCount)',
              'CLEANING',
              Colors.orange.shade800,
              Colors.orange.shade800,
            ),
            const SizedBox(width: 8),
            _buildInteractiveLegendItem(
              'Bảo trì ($maintCount)',
              'MAINTENANCE',
              Colors.purple.shade700,
              Colors.purple.shade700,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveLegendItem(
    String label,
    String statusKey,
    Color activeColor,
    Color? dotColor,
  ) {
    final isSelected = _selectedStatus == statusKey;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedStatus = 'ALL';
          } else {
            _selectedStatus = statusKey;
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withAlpha(30) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeColor.withAlpha(40),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                color: isSelected ? activeColor : Colors.grey.shade800,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Grid view hiển thị các ô phòng
  Widget _buildRoomGrid(List<Map<String, dynamic>> roomsList) {
    if (roomsList.isEmpty) {
      return const Center(
        child: Text(
          'Không có phòng nào trong tầng này.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _fetchRooms(),
      child: GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.55,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: roomsList.length,
        itemBuilder: (context, index) {
          final room = roomsList[index];
          final status = room['Status'] ?? 'AVAILABLE';
          final statusColor = _getStatusColor(status);
          final isVip = (room['RoomType'] ?? '').toString().contains('VIP');

          return Card(
            elevation: 1.5,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(
                color: statusColor.withAlpha(140),
                width: 1.2,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () async {
                final isUpdated = await Navigator.pushNamed(
                  context,
                  '/admin/rooms/detail',
                  arguments: room,
                );

                if (isUpdated == true) {
                  _fetchRooms();
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Hàng trên: Số phòng & Trạng thái
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              'P.${room['RoomNumber']}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (isVip)
                              const Padding(
                                padding: EdgeInsets.only(left: 3.0),
                                child: Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 15,
                                ),
                              ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withAlpha(30),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _getStatusText(status),
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Loại phòng (To hơn, rõ nét hơn)
                    Text(
                      room['RoomType'] ?? '',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Giá phòng
                    Text(
                      '${_formatCurrency(room['Price'])}/đêm',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quản lý phòng'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Thêm phòng mới',
              onPressed: _navigateToAddRoom,
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Tất cả (${_rooms.length})'),
              Tab(text: 'Tầng 1 (${_rooms.where((r) => r['Floor'] == 1).length})'),
              Tab(text: 'Tầng 2 (${_rooms.where((r) => r['Floor'] == 2).length})'),
              Tab(text: 'Tầng 3 (${_rooms.where((r) => r['Floor'] == 3).length})'),
              Tab(text: 'Tầng 4 (${_rooms.where((r) => r['Floor'] == 4).length})'),
            ],
          ),
        ),
        drawer: const AdminDrawer(),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  _buildStatusLegend(),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildRoomGrid(_getRoomsByFloor(null)),
                        _buildRoomGrid(_getRoomsByFloor(1)),
                        _buildRoomGrid(_getRoomsByFloor(2)),
                        _buildRoomGrid(_getRoomsByFloor(3)),
                        _buildRoomGrid(_getRoomsByFloor(4)),
                      ],
                    ),
                  ),
                ],
              ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _navigateToAddRoom,
          icon: const Icon(Icons.add),
          label: const Text('Thêm phòng'),
        ),
      ),
    );
  }
}
