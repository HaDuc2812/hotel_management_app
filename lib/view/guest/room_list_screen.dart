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
  List<Map<String, dynamic>> _filteredRooms = [];

  // Danh sách loại phòng tải ĐỘNG từ Database/API
  List<Map<String, dynamic>> _roomTypes = [];

  bool _isLoading = true;
  bool _isLoadingFilters = true;

  // Filter variables
  String? _selectedRoomType; // null = Tất cả loại phòng

  // Cấu hình các khoảng giá Checkbox
  final List<Map<String, dynamic>> _priceOptions = [
    {"label": "Dưới 600.000đ", "min": 0, "max": 600000},
    {"label": "600.000đ - 1.000.000đ", "min": 600000, "max": 1000000},
    {"label": "1.000.000đ - 1.800.000đ", "min": 1000000, "max": 1800000},
    {"label": "Trên 1.800.000đ", "min": 1800000, "max": 99999999},
  ];

  // Lưu index của các khoảng giá được chọn
  final Set<int> _selectedPriceIndices = {};

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() async {
    await _fetchRoomTypesFromDB();
    await _fetchRooms();
  }

  Future<void> _fetchRoomTypesFromDB() async {
    setState(() => _isLoadingFilters = true);

    // TODO: BACKEND - Call API: GET /api/v1/room-types
    await Future.delayed(const Duration(milliseconds: 300));

    setState(() {
      _roomTypes = [
        {"RoomTypeID": 1, "TypeName": "Standard Single"},
        {"RoomTypeID": 2, "TypeName": "Deluxe Double"},
        {"RoomTypeID": 3, "TypeName": "VIP Suite"},
        {"RoomTypeID": 4, "TypeName": "Family Suite"},
      ];
      _isLoadingFilters = false;
    });
  }

  Future<void> _fetchRooms() async {
    setState(() => _isLoading = true);

    // TODO: BACKEND - Call API: GET /api/v1/rooms
    await Future.delayed(const Duration(milliseconds: 300));

    setState(() {
      _rooms = [
        {
          "RoomID": 1,
          "RoomNumber": "101",
          "RoomType": "Standard Single",
          "Price": 500000,
          "Status": "Available",
          "Description": "Phòng đơn thoáng mát",
        },
        {
          "RoomID": 2,
          "RoomNumber": "102",
          "RoomType": "Standard Single",
          "Price": 500000,
          "Status": "Available",
          "Description": "Phòng đơn tiện nghi cơ bản",
        },
        {
          "RoomID": 3,
          "RoomNumber": "103",
          "RoomType": "Standard Single",
          "Price": 550000,
          "Status": "Occupied",
          "Description": "Phòng đơn gần thang máy",
        },
        {
          "RoomID": 4,
          "RoomNumber": "104",
          "RoomType": "Deluxe Double",
          "Price": 800000,
          "Status": "Available",
          "Description": "Phòng đôi rộng rãi, giường đôi",
        },
        {
          "RoomID": 5,
          "RoomNumber": "105",
          "RoomType": "Deluxe Double",
          "Price": 850000,
          "Status": "Available",
          "Description": "Phòng đôi view cửa sổ thoáng",
        },
        {
          "RoomID": 6,
          "RoomNumber": "106",
          "RoomType": "Deluxe Double",
          "Price": 900000,
          "Status": "Occupied",
          "Description": "Phòng đôi ban công hướng sân vườn",
        },
        {
          "RoomID": 7,
          "RoomNumber": "107",
          "RoomType": "VIP Suite",
          "Price": 1500000,
          "Status": "Available",
          "Description": "Phòng VIP hướng thành phố, bồn tắm",
        },
        {
          "RoomID": 8,
          "RoomNumber": "108",
          "RoomType": "VIP Suite",
          "Price": 1600000,
          "Status": "Occupied",
          "Description": "Phòng VIP nội thất cao cấp",
        },
        {
          "RoomID": 9,
          "RoomNumber": "109",
          "RoomType": "Family Suite",
          "Price": 2000000,
          "Status": "Available",
          "Description": "Phòng gia đình 2 giường lớn, sofa",
        },
        {
          "RoomID": 10,
          "RoomNumber": "110",
          "RoomType": "Family Suite",
          "Price": 2200000,
          "Status": "Available",
          "Description": "Phòng gia đình VIP đầy đủ tiện nghi",
        },
      ];
      _applyFilters();
      _isLoading = false;
    });
  }

  void _applyFilters() {
    final query = _searchController.text.trim().toLowerCase();

    setState(() {
      _filteredRooms = _rooms.where((room) {
        // 1. Lọc theo Số phòng hoặc Mô tả
        final matchesQuery =
            query.isEmpty ||
            room['RoomNumber'].toString().toLowerCase().contains(query) ||
            room['Description'].toString().toLowerCase().contains(query);

        // 2. Lọc theo Loại phòng
        final matchesType =
            _selectedRoomType == null || room['RoomType'] == _selectedRoomType;

        // 3. Lọc theo Checkbox khoảng giá
        final double price = (room['Price'] as num).toDouble();
        bool matchesPrice = _selectedPriceIndices
            .isEmpty; // Nếu không tích chọn khoảng giá nào thì nhận tất cả

        for (int index in _selectedPriceIndices) {
          final option = _priceOptions[index];
          if (price >= option['min'] && price <= option['max']) {
            matchesPrice = true;
            break;
          }
        }

        return matchesQuery && matchesType && matchesPrice;
      }).toList();
    });
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _selectedRoomType = null;
      _selectedPriceIndices.clear();
    });
    _applyFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Danh sách phòng')),
      drawer: const CustomerDrawer(),
      body: Column(
        children: [
          // BỘ LỌC TÌM KIẾM
          Container(
            padding: const EdgeInsets.all(12.0),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Ô tìm kiếm
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Nhập số phòng (VD: 101, 201)...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _applyFilters();
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (_) => _applyFilters(),
                ),
                const SizedBox(height: 10),

                // 2. Dropdown Loại phòng
                _isLoadingFilters
                    ? const LinearProgressIndicator()
                    : DropdownButtonFormField<String>(
                        value: _selectedRoomType,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Loại phòng',
                          prefixIcon: const Icon(Icons.king_bed),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        hint: const Text('Tất cả loại phòng'),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text('Tất cả loại phòng'),
                          ),
                          ..._roomTypes.map((type) {
                            return DropdownMenuItem<String>(
                              value: type['TypeName'].toString(),
                              child: Text(type['TypeName'].toString()),
                            );
                          }),
                        ],
                        onChanged: (val) {
                          setState(() => _selectedRoomType = val);
                          _applyFilters();
                        },
                      ),
                const SizedBox(height: 10),

                // 3. Tiêu đề bộ lọc giá & Nút Reset
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Khoảng giá chọn:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    if (_selectedRoomType != null ||
                        _selectedPriceIndices.isNotEmpty ||
                        _searchController.text.isNotEmpty)
                      TextButton.icon(
                        onPressed: _resetFilters,
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text(
                          'Xóa lọc',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),

                // 4. Các Checkbox chọn mức giá (Dạng lưới Wrap)
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: List.generate(_priceOptions.length, (index) {
                    final isChecked = _selectedPriceIndices.contains(index);
                    return FilterChip(
                      label: Text(
                        _priceOptions[index]['label'],
                        style: TextStyle(
                          fontSize: 12,
                          color: isChecked ? Colors.white : Colors.black87,
                        ),
                      ),
                      selected: isChecked,
                      selectedColor: Theme.of(context).primaryColor,
                      onSelected: (bool selected) {
                        setState(() {
                          if (selected) {
                            _selectedPriceIndices.add(index);
                          } else {
                            _selectedPriceIndices.remove(index);
                          }
                        });
                        _applyFilters();
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // DANH SÁCH PHÒNG LỌC ĐƯỢC
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredRooms.isEmpty
                ? const Center(child: Text('Không tìm thấy phòng phù hợp.'))
                : RefreshIndicator(
                    onRefresh: () async => _loadInitialData(),
                    child: ListView.builder(
                      itemCount: _filteredRooms.length,
                      itemBuilder: (context, index) {
                        final room = _filteredRooms[index];
                        final isAvailable = room['Status'] == 'Available';

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                'https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=200&q=80',
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(
                              'Phòng ${room['RoomNumber']} - ${room['RoomType'] ?? ''}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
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
          ),
        ],
      ),
    );
  }
}
