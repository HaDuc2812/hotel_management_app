import 'package:flutter/material.dart';
import 'package:hotel_manager/view_admin/admin_add_room.dart';
import 'package:hotel_manager/view_admin/admin_drawer.dart';
import 'package:hotel_manager/view_admin/admin_edit_rooms.dart';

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
          "FK_RoomTypeID": 1,
          "Price": 500000,
          "Status": "Available",
          "Description": "Phòng VIP",
        },
        {
          "RoomID": 2,
          "RoomNumber": "102",
          "FK_RoomTypeID": 2,
          "Price": 750000,
          "Status": "Occupied",
          "Description": "Phòng đôi",
        },
      ];
      _isLoading = false;
    });
  }

  void _deleteRoom(int roomId) async {
    // TODO: BACKEND - Call API: DELETE /api/v1/admin/rooms/$roomId
    _fetchRooms();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý phòng')),
      drawer: const AdminDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Chuyển sang màn hình tạo phòng riêng
          final isUpdated = await Navigator.pushNamed(
            context,
            '/admin/rooms/add',
          );
          if (isUpdated == true) _fetchRooms();
        },
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _rooms.length,
              itemBuilder: (context, index) {
                final room = _rooms[index];
                return Card(
                  child: ListTile(
                    title: Text(
                      'Phòng ${room['RoomNumber']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Giá: ${room['Price']} VNĐ | Trạng thái: ${room['Status']}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () async {
                            // Chuyển sang màn hình sửa phòng riêng kèm arguments
                            final isUpdated = await Navigator.pushNamed(
                              context,
                              '/admin/rooms/edit',
                              arguments: room,
                            );
                            if (isUpdated == true) _fetchRooms();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteRoom(room['RoomID']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
