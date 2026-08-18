import 'package:flutter/material.dart';
import 'package:hotel_manager/view_admin/admin_drawer.dart';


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

    // TODO: BACKEND - Call API: GET /api/v1/admin/rooms
    await Future.delayed(const Duration(milliseconds: 300));

    setState(() {
      _rooms = [
        {
          "RoomID": 1,
          "RoomNumber": "101",
          "RoomType": "Standard Single",
          "Price": 500000,
          "Status": "Available",
          "Description": "Phòng đơn đầy đủ tiện nghi cơ bản, máy lạnh, wifi.",
        },
        {
          "RoomID": 2,
          "RoomNumber": "201",
          "RoomType": "Deluxe Double",
          "Price": 1200000,
          "Status": "Occupied",
          "Description": "Phòng đôi cao cấp, hướng nhìn ra thành phố.",
        },
      ];
      _isLoading = false;
    });
  }

  void _navigateToAddRoom() async {
    final isAdded = await Navigator.pushNamed(context, '/admin/rooms/add');
    if (isAdded == true) {
      _fetchRooms(); // Tải lại danh sách sau khi thêm thành công
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý phòng'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Thêm phòng mới',
            onPressed: _navigateToAddRoom,
          ),
        ],
      ),
      drawer: const AdminDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _rooms.length,
              itemBuilder: (context, index) {
                final room = _rooms[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(room['RoomNumber'])),
                    title: Text('${room['RoomType']} - ${room['Price']} VNĐ'),
                    subtitle: Text('Trạng thái: ${room['Status']}'),
                    trailing: const Icon(Icons.chevron_right),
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
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddRoom,
        icon: const Icon(Icons.add),
        label: const Text('Thêm phòng'),
      ),
    );
  }
}
