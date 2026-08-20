import 'package:flutter/material.dart';
import '../../services/staff_service.dart';

class RoomMatrixScreen extends StatefulWidget {
  const RoomMatrixScreen({super.key});

  @override
  State<RoomMatrixScreen> createState() => _RoomMatrixScreenState();
}

class _RoomMatrixScreenState extends State<RoomMatrixScreen> {
  List<Map<String, dynamic>> _rooms = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchRooms();
  }

  void _fetchRooms() async {
    setState(() => _isLoading = true);

    final result = await StaffService.getRooms();

    if (!mounted) return;

    setState(() {
      if (result['success'] == true && result['data'] is List) {
        final List list = result['data'];
        _rooms = list.map((raw) {
          final item = Map<String, dynamic>.from(raw as Map);
          final rt = item['roomTypeId'];
          final activeB = item['activeBooking'];
          final roomNumStr = (item['roomNumber'] ?? '').toString();

          int floor = 1;
          if (roomNumStr.isNotEmpty) {
            floor = int.tryParse(roomNumStr[0]) ?? 1;
          }

          return {
            "_id": item['_id']?.toString() ?? '',
            "RoomID": item['_id']?.toString() ?? '',
            "RoomNumber": roomNumStr,
            "Floor": floor,
            "Price": item['price'] ?? 0,
            "RoomType": rt is Map ? (rt['typeName'] ?? 'Tiêu chuẩn') : 'Tiêu chuẩn',
            "Status": (item['status'] ?? 'AVAILABLE').toString().toUpperCase(),
            "Capacity": rt is Map ? rt['capacity'] ?? 2 : 2,
            "Description": item['description'] ?? '',
            "ActiveBooking": activeB is Map ? Map<String, dynamic>.from(activeB) : null,
          };
        }).toList();
      } else {
        _rooms = [];
      }
      _isLoading = false;
    });
  }

  String _selectedStatus = 'ALL';

  // Lọc phòng theo tầng, tìm kiếm & trạng thái đã chọn
  List<Map<String, dynamic>> _getRoomsByFloor(int? floor) {
    return _rooms.where((room) {
      // 1. Lọc theo tầng
      if (floor != null && room['Floor'] != floor) {
        return false;
      }
      // 2. Lọc theo trạng thái bấm trên Legend
      if (_selectedStatus != 'ALL' && room['Status'] != _selectedStatus) {
        return false;
      }
      // 3. Lọc theo từ khóa tìm kiếm
      if (_searchQuery.trim().isNotEmpty) {
        final query = _searchQuery.toLowerCase().trim();
        final num = (room['RoomNumber'] ?? '').toString().toLowerCase();
        final type = (room['RoomType'] ?? '').toString().toLowerCase();
        final activeB = room['ActiveBooking'] as Map<String, dynamic>?;
        final guest = (activeB?['customerName'] ?? '').toString().toLowerCase();
        return num.contains(query) || type.contains(query) || guest.contains(query);
      }
      return true;
    }).toList();
  }

  void _navigateToRoomDetail(Map<String, dynamic> room) async {
    final isUpdated = await Navigator.pushNamed(
      context,
      '/staff/staff-room-detail',
      arguments: room,
    );
    if (isUpdated == true) {
      _fetchRooms();
    }
  }

  Widget _buildLegend() {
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
              'Đã đặt ($occCount)',
              'OCCUPIED',
              Colors.red.shade700,
              Colors.red.shade700,
            ),
            const SizedBox(width: 8),
            _buildInteractiveLegendItem(
              'Cần dọn ($cleanCount)',
              'CLEANING',
              Colors.orange.shade800,
              Colors.orange.shade800,
            ),
            const SizedBox(width: 8),
            _buildInteractiveLegendItem(
              'Bảo trì ($maintCount)',
              'MAINTENANCE',
              Colors.grey.shade700,
              Colors.grey.shade700,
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
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomGrid(List<Map<String, dynamic>> rooms) {
    if (rooms.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.meeting_room_outlined, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Không tìm thấy phòng phù hợp'
                  : 'Chưa có dữ liệu phòng cho tầng này.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _fetchRooms(),
      child: GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.5,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: rooms.length,
        itemBuilder: (context, index) {
          final room = rooms[index];
          return _RoomCardWidget(
            room: room,
            onTap: () => _navigateToRoomDetail(room),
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
          title: const Text('Sơ Đồ 48 Phòng Khách Sạn'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Tải lại',
              onPressed: _fetchRooms,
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
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Thanh tìm kiếm
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Tìm theo Số phòng (101, 201...) hoặc Tên khách...',
                        hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
                        prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () => setState(() => _searchQuery = ''),
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (val) => setState(() => _searchQuery = val),
                    ),
                  ),

                  // Legend
                  _buildLegend(),

                  const Divider(height: 1),

                  // Tab Views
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
      ),
    );
  }
}

class _RoomCardWidget extends StatelessWidget {
  final Map<String, dynamic> room;
  final VoidCallback onTap;

  const _RoomCardWidget({required this.room, required this.onTap});

  Color _getCardColor(String status) {
    switch (status) {
      case 'OCCUPIED':
        return Colors.red.shade700;
      case 'CLEANING':
        return Colors.orange.shade800;
      case 'MAINTENANCE':
        return Colors.grey.shade700;
      case 'AVAILABLE':
      default:
        return Colors.green.shade700;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'OCCUPIED':
        return 'Đang có khách';
      case 'CLEANING':
        return 'Đang dọn dẹp';
      case 'MAINTENANCE':
        return 'Đang bảo trì';
      case 'AVAILABLE':
      default:
        return 'Phòng trống';
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'OCCUPIED':
        return Icons.person;
      case 'CLEANING':
        return Icons.cleaning_services;
      case 'MAINTENANCE':
        return Icons.build;
      case 'AVAILABLE':
      default:
        return Icons.meeting_room;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String status = room['Status'] ?? 'AVAILABLE';
    final activeB = room['ActiveBooking'] as Map<String, dynamic>?;
    final guestName = activeB?['customerName']?.toString();
    final isVip = (room['RoomType'] ?? '').toString().contains('VIP');

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          color: _getCardColor(status),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'P.${room['RoomNumber']}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (isVip) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.star, color: Colors.amber, size: 14),
                      ],
                    ],
                  ),
                  Icon(_getStatusIcon(status), color: Colors.white, size: 18),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room['RoomType'] ?? 'Tiêu chuẩn',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  if (guestName != null && guestName.isNotEmpty)
                    Text(
                      'Khách: $guestName',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  else
                    Text(
                      _getStatusText(status),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
