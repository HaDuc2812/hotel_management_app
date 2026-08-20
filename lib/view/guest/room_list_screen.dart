import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hotel_manager/view/guest/customer_drawer.dart';
import '../../core/constants/api_constants.dart';

class RoomsListScreen extends StatefulWidget {
  const RoomsListScreen({super.key});

  @override
  State<RoomsListScreen> createState() => _RoomsListScreenState();
}

class _RoomsListScreenState extends State<RoomsListScreen> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _rooms = [];
  List<Map<String, dynamic>> _roomTypes = [];

  bool _isLoading = true;

  // Filter variables
  String? _selectedRoomTypeId; // null = Tất cả
  String _selectedStatusFilter = 'ALL'; // ALL, AVAILABLE, OCCUPIED

  // Cấu hình các khoảng giá Checkbox
  final List<Map<String, dynamic>> _priceOptions = [
    {"label": "Dưới 600.000đ", "min": 0, "max": 600000},
    {"label": "600.000đ - 1.000.000đ", "min": 600000, "max": 1000000},
    {"label": "1.000.000đ - 1.800.000đ", "min": 1000000, "max": 1800000},
    {"label": "Trên 1.800.000đ", "min": 1800000, "max": 99999999},
  ];

  final Set<int> _selectedPriceIndices = {};

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _fetchRoomTypesFromDB(),
      _fetchRooms(),
    ]);
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchRoomTypesFromDB() async {
    try {
      final res = await http.get(Uri.parse('${ApiConstants.baseUrl}/rooms/types'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && data['data'] is List) {
          final List list = data['data'];
          _roomTypes = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }
      }
    } catch (_) {}
  }

  Future<void> _fetchRooms() async {
    try {
      final res = await http.get(Uri.parse('${ApiConstants.baseUrl}/rooms'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && data['data'] is List) {
          final List list = data['data'];
          _rooms = list.map((raw) {
            final item = Map<String, dynamic>.from(raw as Map);
            final rt = item['roomTypeId'];
            final images = item['images'] as List?;
            String? cover;
            if (images != null && images.isNotEmpty) {
              cover = images[0]?.toString();
            } else if (rt is Map && rt['imageUrl'] != null) {
              cover = rt['imageUrl']?.toString();
            }

            return {
              "_id": item['_id']?.toString() ?? '',
              "RoomID": item['_id']?.toString() ?? '',
              "RoomNumber": item['roomNumber']?.toString() ?? '',
              "RoomTypeID": rt is Map ? rt['_id']?.toString() : null,
              "RoomType": rt is Map ? (rt['typeName'] ?? 'Tiêu chuẩn') : 'Tiêu chuẩn',
              "Price": item['price'] ?? (rt is Map ? rt['basePrice'] ?? 0 : 0),
              "Status": (item['status'] ?? 'AVAILABLE').toString().toUpperCase(),
              "Floor": item['floor'] ?? 1,
              "Description": item['description'] ??
                  (rt is Map ? rt['description'] ?? '' : ''),
              "ImageUrl": cover ??
                  'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=400&q=80',
            };
          }).toList();
        }
      }
    } catch (_) {}
  }

  // Format tiền tệ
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

  // Lọc phòng theo Search + RoomType + Price + Status
  List<Map<String, dynamic>> _getFilteredRooms() {
    return _rooms.where((room) {
      // 1. Lọc theo Tìm kiếm
      final query = _searchController.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        final rNum = (room['RoomNumber'] ?? '').toString().toLowerCase();
        final rType = (room['RoomType'] ?? '').toString().toLowerCase();
        if (!rNum.contains(query) && !rType.contains(query)) {
          return false;
        }
      }

      // 2. Lọc theo Loại phòng
      if (_selectedRoomTypeId != null) {
        if (room['RoomTypeID'] != _selectedRoomTypeId) {
          return false;
        }
      }

      // 3. Lọc theo Trạng thái
      if (_selectedStatusFilter != 'ALL') {
        if (room['Status'] != _selectedStatusFilter) {
          return false;
        }
      }

      // 4. Lọc theo Khoảng giá
      if (_selectedPriceIndices.isNotEmpty) {
        final price = (room['Price'] as num?)?.toDouble() ?? 0.0;
        bool matchPrice = false;
        for (var index in _selectedPriceIndices) {
          final opt = _priceOptions[index];
          if (price >= opt['min'] && price <= opt['max']) {
            matchPrice = true;
            break;
          }
        }
        if (!matchPrice) return false;
      }

      return true;
    }).toList();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'AVAILABLE':
        return Colors.green;
      case 'OCCUPIED':
        return Colors.red;
      case 'CLEANING':
        return Colors.orange;
      case 'MAINTENANCE':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'AVAILABLE':
        return 'Còn trống';
      case 'OCCUPIED':
        return 'Đang có khách';
      case 'CLEANING':
        return 'Đang dọn dẹp';
      case 'MAINTENANCE':
        return 'Bảo trì';
      default:
        return status;
    }
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Bộ lọc tìm kiếm',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              _selectedRoomTypeId = null;
                              _selectedStatusFilter = 'ALL';
                              _selectedPriceIndices.clear();
                            });
                            setState(() {});
                          },
                          child: const Text('Đặt lại'),
                        ),
                      ],
                    ),
                    const Divider(),

                    // Hạng phòng
                    const Text(
                      'Hạng phòng',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Tất cả'),
                          selected: _selectedRoomTypeId == null,
                          onSelected: (val) {
                            setModalState(() => _selectedRoomTypeId = null);
                            setState(() {});
                          },
                        ),
                        ..._roomTypes.map((rt) {
                          final isSel = _selectedRoomTypeId == rt['_id'];
                          return ChoiceChip(
                            label: Text(rt['typeName'] ?? ''),
                            selected: isSel,
                            onSelected: (val) {
                              setModalState(
                                () => _selectedRoomTypeId = val ? rt['_id'] : null,
                              );
                              setState(() {});
                            },
                          );
                        }),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Trạng thái phòng
                    const Text(
                      'Trạng thái',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Tất cả'),
                          selected: _selectedStatusFilter == 'ALL',
                          onSelected: (val) {
                            setModalState(() => _selectedStatusFilter = 'ALL');
                            setState(() {});
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Còn trống'),
                          selected: _selectedStatusFilter == 'AVAILABLE',
                          selectedColor: Colors.green.shade100,
                          onSelected: (val) {
                            setModalState(
                              () => _selectedStatusFilter = val ? 'AVAILABLE' : 'ALL',
                            );
                            setState(() {});
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Đang có khách'),
                          selected: _selectedStatusFilter == 'OCCUPIED',
                          selectedColor: Colors.red.shade100,
                          onSelected: (val) {
                            setModalState(
                              () => _selectedStatusFilter = val ? 'OCCUPIED' : 'ALL',
                            );
                            setState(() {});
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Khoảng giá
                    const Text(
                      'Khoảng giá (mỗi đêm)',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    ..._priceOptions.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final opt = entry.value;
                      return CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(opt['label'], style: const TextStyle(fontSize: 13)),
                        value: _selectedPriceIndices.contains(idx),
                        onChanged: (val) {
                          setModalState(() {
                            if (val == true) {
                              _selectedPriceIndices.add(idx);
                            } else {
                              _selectedPriceIndices.remove(idx);
                            }
                          });
                          setState(() {});
                        },
                      );
                    }),

                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Áp dụng bộ lọc',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _getFilteredRooms();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách phòng'),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: _selectedRoomTypeId != null ||
                  _selectedStatusFilter != 'ALL' ||
                  _selectedPriceIndices.isNotEmpty,
              child: const Icon(Icons.filter_list),
            ),
            tooltip: 'Bộ lọc',
            onPressed: _showFilterModal,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại',
            onPressed: _loadInitialData,
          ),
        ],
      ),
      drawer: const CustomerDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Thanh tìm kiếm
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Tìm theo Số phòng (101, 201...) hoặc Hạng phòng...',
                      hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
                      prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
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
                    onChanged: (val) => setState(() {}),
                  ),
                ),

                // Thanh hiển thị số lượng phòng
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Hiển thị: ${filteredList.length} / ${_rooms.length} phòng',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      if (_selectedRoomTypeId != null ||
                          _selectedStatusFilter != 'ALL' ||
                          _selectedPriceIndices.isNotEmpty)
                        InkWell(
                          onTap: () {
                            setState(() {
                              _selectedRoomTypeId = null;
                              _selectedStatusFilter = 'ALL';
                              _selectedPriceIndices.clear();
                            });
                          },
                          child: const Text(
                            'Xóa bộ lọc',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const Divider(height: 8),

                // Danh sách phòng dạng Card sang trọng
                Expanded(
                  child: filteredList.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.meeting_room_outlined,
                                size: 50,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Không tìm thấy phòng nào phù hợp.',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: () async => _loadInitialData(),
                          child: ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: filteredList.length,
                            itemBuilder: (context, index) {
                              final room = filteredList[index];
                              final status = (room['Status'] ?? 'AVAILABLE').toString();
                              final statusColor = _getStatusColor(status);
                              final isAvailable = status == 'AVAILABLE';
                              final isVip = (room['RoomType'] ?? '')
                                  .toString()
                                  .contains('VIP');

                              return Card(
                                elevation: 2,
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      '/customer/room-details',
                                      arguments: room,
                                    );
                                  },
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Ảnh phòng có Badge Tầng + Trạng thái
                                      Stack(
                                        children: [
                                          Image.network(
                                            room['ImageUrl'],
                                            height: 140,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                Container(
                                              height: 140,
                                              color: Colors.grey.shade300,
                                              child: const Icon(Icons.hotel),
                                            ),
                                          ),
                                          // Badge Số phòng
                                          Positioned(
                                            top: 10,
                                            left: 10,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.black.withAlpha(180),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                'Phòng ${room['RoomNumber']}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          ),
                                          // Badge Trạng thái
                                          Positioned(
                                            top: 10,
                                            right: 10,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: statusColor,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                _getStatusText(status),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      // Thông tin chi tiết phòng
                                      Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    if (isVip) ...[
                                                      const Icon(Icons.star,
                                                          color: Colors.amber,
                                                          size: 16),
                                                      const SizedBox(width: 4),
                                                    ],
                                                    Text(
                                                      room['RoomType'],
                                                      style: TextStyle(
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 15,
                                                        color: isVip
                                                            ? Colors.amber.shade900
                                                            : Colors.black87,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Text(
                                                  'Tầng ${room['Floor']}',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              room['Description'] ?? '',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey.shade600,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const Divider(height: 16),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              children: [
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    const Text(
                                                      'Giá mỗi đêm',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                    Text(
                                                      _formatCurrency(room['Price']),
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.bold,
                                                        color: Colors.blue.shade700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                ElevatedButton(
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: isAvailable
                                                        ? Theme.of(context).primaryColor
                                                        : Colors.grey.shade400,
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                      horizontal: 16,
                                                      vertical: 8,
                                                    ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(8),
                                                    ),
                                                  ),
                                                  onPressed: () {
                                                    Navigator.pushNamed(
                                                      context,
                                                      '/customer/room-details',
                                                      arguments: room,
                                                    );
                                                  },
                                                  child: Text(
                                                    isAvailable
                                                        ? 'Đặt phòng'
                                                        : 'Xem chi tiết',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 12.5,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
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
