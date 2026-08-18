import 'package:flutter/material.dart';

/*
================================================================================
TODO: BACKEND INTEGRATION - ROOM MATRIX API
================================================================================
1. API Endpoint:
   GET /api/v1/staff/rooms/matrix

2. Query Parameters (Optional):
   - floor (int): Lọc theo tầng nếu Backend muốn paginate/load từng tầng.
   - status (String): Lọc theo trạng thái phòng (AVAILABLE, OCCUPIED,...).

3. Headers:
   {
     "Authorization": "Bearer <JWT_TOKEN>",
     "Content-Type": "application/json"
   }

4. Expected Response JSON Payload (HTTP 200 OK):
   {
     "statusCode": 200,
     "message": "Room matrix fetched successfully",
     "data": [
       {
         "roomId": 1,
         "number": "101",
         "floor": 1,
         "type": "SINGLE",          // Enum: SINGLE | DOUBLE | VIP | SUITE
         "status": "AVAILABLE",      // Enum: AVAILABLE | OCCUPIED | CLEANING | MAINTENANCE
         "guestName": null,         // String? (Tên khách nếu phòng đang có người)
         "phone": null,             // String? (SĐT khách)
         "pricePerNight": 500000    // double
       },
       {
         "roomId": 2,
         "number": "102",
         "floor": 1,
         "type": "DOUBLE",
         "status": "OCCUPIED",
         "guestName": "Nguyễn Văn An",
         "phone": "0901234567",
         "pricePerNight": 800000
       }
     ]
   }

5. Business Logic Notes for Backend Dev:
   - Các enum `status` bắt buộc gửi về chuẩn chuỗi in hoa: 'AVAILABLE', 'OCCUPIED', 'CLEANING', 'MAINTENANCE'.
   - Mảng trả về nên được sắp xếp tăng dần theo `floor` và `number`.
================================================================================
*/

class RoomMatrixScreen extends StatefulWidget {
  const RoomMatrixScreen({super.key});

  @override
  State<RoomMatrixScreen> createState() => _RoomMatrixScreenState();
}

class _RoomMatrixScreenState extends State<RoomMatrixScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Danh sách các tầng hiển thị trên TabBar
  final List<int> _floors = [1, 2, 3, 4, 5];

  // TODO [BACKEND]: Thay thế danh sách mock này bằng state biến `_roomsData`
  // lấy từ API `GET /api/v1/staff/rooms/matrix` qua FutureBuilder hoặc State Management (Provider/Bloc)
  final List<Map<String, dynamic>> _roomsData = [
    // ------------------- TẦNG 1 (101 -> 110) -------------------
    {
      'number': '101',
      'floor': 1,
      'type': 'Đơn',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '102',
      'floor': 1,
      'type': 'Đơn',
      'status': 'OCCUPIED',
      'guest': 'Nguyễn Văn An',
      'phone': '0901234567',
    },
    {
      'number': '103',
      'floor': 1,
      'type': 'Đôi',
      'status': 'OCCUPIED',
      'guest': 'Trần Thị Bình',
      'phone': '0912345678',
    },
    {
      'number': '104',
      'floor': 1,
      'type': 'Đôi',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '105',
      'floor': 1,
      'type': 'VIP',
      'status': 'CLEANING',
      'guest': null,
      'phone': null,
    },
    {
      'number': '106',
      'floor': 1,
      'type': 'Đơn',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '107',
      'floor': 1,
      'type': 'Đôi',
      'status': 'OCCUPIED',
      'guest': 'Lê Hoàng Cường',
      'phone': '0923456789',
    },
    {
      'number': '108',
      'floor': 1,
      'type': 'Đơn',
      'status': 'MAINTENANCE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '109',
      'floor': 1,
      'type': 'VIP',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '110',
      'floor': 1,
      'type': 'Suite',
      'status': 'OCCUPIED',
      'guest': 'Pham Quốc Dung',
      'phone': '0934567890',
    },

    // ------------------- TẦNG 2 (201 -> 210) -------------------
    {
      'number': '201',
      'floor': 2,
      'type': 'Đơn',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '202',
      'floor': 2,
      'type': 'Đơn',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '203',
      'floor': 2,
      'type': 'Đôi',
      'status': 'OCCUPIED',
      'guest': 'Hoàng Văn Em',
      'phone': '0945678901',
    },
    {
      'number': '204',
      'floor': 2,
      'type': 'Đôi',
      'status': 'OCCUPIED',
      'guest': 'Vũ Thị Giang',
      'phone': '0956789012',
    },
    {
      'number': '205',
      'floor': 2,
      'type': 'VIP',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '206',
      'floor': 2,
      'type': 'Đơn',
      'status': 'CLEANING',
      'guest': null,
      'phone': null,
    },
    {
      'number': '207',
      'floor': 2,
      'type': 'Đôi',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '208',
      'floor': 2,
      'type': 'Đơn',
      'status': 'OCCUPIED',
      'guest': 'Đặng Minh Hải',
      'phone': '0967890123',
    },
    {
      'number': '209',
      'floor': 2,
      'type': 'VIP',
      'status': 'OCCUPIED',
      'guest': 'Bùi Thanh Hương',
      'phone': '0978901234',
    },
    {
      'number': '210',
      'floor': 2,
      'type': 'Suite',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },

    // ------------------- TẦNG 3 (301 -> 310) -------------------
    {
      'number': '301',
      'floor': 3,
      'type': 'Đơn',
      'status': 'OCCUPIED',
      'guest': 'Ngô Văn Khoa',
      'phone': '0989012345',
    },
    {
      'number': '302',
      'floor': 3,
      'type': 'Đơn',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '303',
      'floor': 3,
      'type': 'Đôi',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '304',
      'floor': 3,
      'type': 'Đôi',
      'status': 'MAINTENANCE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '305',
      'floor': 3,
      'type': 'VIP',
      'status': 'OCCUPIED',
      'guest': 'Phan Thị Liên',
      'phone': '0990123456',
    },
    {
      'number': '306',
      'floor': 3,
      'type': 'Đơn',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '307',
      'floor': 3,
      'type': 'Đôi',
      'status': 'OCCUPIED',
      'guest': 'Đỗ Đức Mạnh',
      'phone': '0901112233',
    },
    {
      'number': '308',
      'floor': 3,
      'type': 'Đơn',
      'status': 'CLEANING',
      'guest': null,
      'phone': null,
    },
    {
      'number': '309',
      'floor': 3,
      'type': 'VIP',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '310',
      'floor': 3,
      'type': 'Suite',
      'status': 'OCCUPIED',
      'guest': 'Trịnh Hồng Ngát',
      'phone': '0912223344',
    },

    // ------------------- TẦNG 4 (401 -> 410) -------------------
    {
      'number': '401',
      'floor': 4,
      'type': 'Đơn',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '402',
      'floor': 4,
      'type': 'Đơn',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '403',
      'floor': 4,
      'type': 'Đôi',
      'status': 'OCCUPIED',
      'guest': 'Hồ Văn Ôn',
      'phone': '0923334455',
    },
    {
      'number': '404',
      'floor': 4,
      'type': 'Đôi',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '405',
      'floor': 4,
      'type': 'VIP',
      'status': 'OCCUPIED',
      'guest': 'Lý Thị Phương',
      'phone': '0934445566',
    },
    {
      'number': '406',
      'floor': 4,
      'type': 'Đơn',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '407',
      'floor': 4,
      'type': 'Đôi',
      'status': 'CLEANING',
      'guest': null,
      'phone': null,
    },
    {
      'number': '408',
      'floor': 4,
      'type': 'Đơn',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '409',
      'floor': 4,
      'type': 'VIP',
      'status': 'OCCUPIED',
      'guest': 'Mai Văn Quân',
      'phone': '0945556677',
    },
    {
      'number': '410',
      'floor': 4,
      'type': 'Suite',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },

    // ------------------- TẦNG 5 (501 -> 510) -------------------
    {
      'number': '501',
      'floor': 5,
      'type': 'VIP',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '502',
      'floor': 5,
      'type': 'VIP',
      'status': 'OCCUPIED',
      'guest': 'Dương Tấn Sang',
      'phone': '0956667788',
    },
    {
      'number': '503',
      'floor': 5,
      'type': 'VIP',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '504',
      'floor': 5,
      'type': 'Suite',
      'status': 'OCCUPIED',
      'guest': 'Cao Thị Tú',
      'phone': '0967778899',
    },
    {
      'number': '505',
      'floor': 5,
      'type': 'Suite',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '506',
      'floor': 5,
      'type': 'VIP',
      'status': 'CLEANING',
      'guest': null,
      'phone': null,
    },
    {
      'number': '507',
      'floor': 5,
      'type': 'Suite',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '508',
      'floor': 5,
      'type': 'VIP',
      'status': 'MAINTENANCE',
      'guest': null,
      'phone': null,
    },
    {
      'number': '509',
      'floor': 5,
      'type': 'Suite',
      'status': 'OCCUPIED',
      'guest': 'Nguyễn Hoàng Uyên',
      'phone': '0978889900',
    },
    {
      'number': '510',
      'floor': 5,
      'type': 'President Suite',
      'status': 'AVAILABLE',
      'guest': null,
      'phone': null,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _floors.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Lọc phòng theo tầng hiện tại
  List<Map<String, dynamic>> _getRoomsByFloor(int floor) {
    return _roomsData.where((room) => room['floor'] == floor).toList();
  }

  /// Điều hướng sang màn hình Chi tiết phòng
  void _navigateToRoomDetail(Map<String, dynamic> room) {
    Navigator.pushNamed(context, '/staff/staff-room-detail', arguments: room);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sơ Đồ Phòng Khách Sạn'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
          tabs: _floors.map((floor) => Tab(text: 'TẦNG $floor')).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _floors.map((floor) {
          final roomsInFloor = _getRoomsByFloor(floor);
          return _buildFloorGridView(roomsInFloor);
        }).toList(),
      ),
    );
  }

  /// Render lưới phòng cho từng Tab Tầng
  Widget _buildFloorGridView(List<Map<String, dynamic>> rooms) {
    if (rooms.isEmpty) {
      return const Center(child: Text('Chưa có dữ liệu phòng cho tầng này'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.3,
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
    );
  }
}

// Widget thẻ hiển thị thông tin nhanh từng phòng
class _RoomCardWidget extends StatelessWidget {
  final Map<String, dynamic> room;
  final VoidCallback onTap;

  const _RoomCardWidget({required this.room, required this.onTap});

  // Mapped màu sắc theo Enum trạng thái trả về từ DB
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
        return 'Đang dọn phòng';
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
    final String status = room['status'] ?? 'AVAILABLE';

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: _getCardColor(status),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'P.${room['number']}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Icon(_getStatusIcon(status), color: Colors.white, size: 22),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Loại: ${room['type']}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  _getStatusText(status),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
