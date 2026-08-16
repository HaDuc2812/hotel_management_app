import 'package:flutter/material.dart';
import 'package:hotel_manager/view/guest/customer_drawer.dart';

class RoomsListScreen extends StatefulWidget {
  const RoomsListScreen({super.key});

  @override
  State<RoomsListScreen> createState() => _RoomsListScreenState();
}

class _RoomsListScreenState extends State<RoomsListScreen> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _rooms = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRooms();
  }

  void _fetchRooms() async {
    setState(() => _isLoading = true);

    // TODO: BACKEND - Call API: GET /api/v1/rooms?search=${_searchController.text}
    // Expected response format:
    // [
    //   {"RoomID": 1, "RoomNumber": "101", "Price": 500000, "Status": "Available", "Description": "..."}
    // ]

    await Future.delayed(const Duration(milliseconds: 300)); // Demo delay
    setState(() {
      _rooms = [
        {
          "RoomID": 1,
          "RoomNumber": "101",
          "Price": 500000,
          "Status": "Available",
          "Description": "Phòng đơn thoáng mát",
        },
        {
          "RoomID": 2,
          "RoomNumber": "102",
          "Price": 800000,
          "Status": "Available",
          "Description": "Phòng đôi view thành phố",
        },
        {
          "RoomID": 3,
          "RoomNumber": "201",
          "Price": 1200000,
          "Status": "Occupied",
          "Description": "Phòng VIP ban công",
        },
      ];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Danh sách phòng')),
      drawer: const CustomerDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Tìm số phòng, loại phòng...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _fetchRooms,
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _rooms.length,
                    itemBuilder: (context, index) {
                      final room = _rooms[index];
                      final isAvailable = room['Status'] == 'Available';

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            // TODO: BACKEND - Load image URL dynamically from server
                            child: Image.network(
                              'https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=200&q=80',
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(
                            'Phòng ${room['RoomNumber']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${room['Price']} VNĐ / đêm'),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isAvailable
                                  ? Colors.green.shade100
                                  : Colors.red.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isAvailable ? 'Trống' : 'Đã đặt',
                              style: TextStyle(
                                color: isAvailable
                                    ? Colors.green.shade900
                                    : Colors.red.shade900,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/customer/room-details',
                              arguments: room,
                            );
                          },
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
