import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hotel_manager/view/guest/customer_drawer.dart';
import '../../core/constants/api_constants.dart';
import '../../services/auth_service.dart';

class RoomsListScreen extends StatefulWidget {
  const RoomsListScreen({super.key});

  @override
  State<RoomsListScreen> createState() => _RoomsListScreenState();
}

class _RoomsListScreenState extends State<RoomsListScreen> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _rooms = [];
  List<Map<String, dynamic>> _roomTypes = [];
  List<int> _availableFloors = [];

  bool _isLoading = true;
  bool _isLoggedIn = false;

  // Filter & Sort variables
  String? _selectedRoomTypeId; // null = Tất cả
  int? _selectedFloor; // null = Tất cả tầng
  String _selectedStatusFilter = 'ALL'; // ALL, AVAILABLE, OCCUPIED
  String _selectedSortBy = 'DEFAULT'; // DEFAULT, PRICE_ASC, PRICE_DESC, ROOM_DESC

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadInitialData() async {
    setState(() => _isLoading = true);
    final loggedIn = await AuthService.isLoggedIn();
    await Future.wait([
      _fetchRoomTypesFromDB(),
      _fetchRooms(),
    ]);
    if (mounted) {
      setState(() {
        _isLoggedIn = loggedIn;
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchRoomTypesFromDB() async {
    try {
      final res = await http.get(Uri.parse('${ApiConstants.baseUrl}/rooms/types'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data != null && data['success'] == true && data['data'] is List) {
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
        if (data != null && data['success'] == true && data['data'] is List) {
          final List list = data['data'];
          final Set<int> floors = {};

          _rooms = list.map((raw) {
            final item = Map<String, dynamic>.from(raw as Map);
            final dynamic rt = item['roomTypeId'];
            final dynamic rawImages = item['images'];
            String? cover;

            if (rawImages is List && rawImages.isNotEmpty && rawImages[0] != null) {
              final firstImg = rawImages[0].toString().trim();
              if (firstImg.isNotEmpty) cover = firstImg;
            } else if (rt is Map && rt['imageUrl'] != null) {
              final typeImg = rt['imageUrl'].toString().trim();
              if (typeImg.isNotEmpty) cover = typeImg;
            }

            final String roomNum = (item['roomNumber'] ?? '').toString().trim();
            int parsedFloor = 1;
            if (item['floor'] != null) {
              parsedFloor = (item['floor'] is num)
                  ? (item['floor'] as num).toInt()
                  : (int.tryParse(item['floor'].toString()) ?? 1);
            } else if (roomNum.isNotEmpty) {
              parsedFloor = int.tryParse(roomNum[0]) ?? 1;
            }
            floors.add(parsedFloor);

            final dynamic priceVal = item['price'] ?? (rt is Map ? rt['basePrice'] : 0) ?? 0;
            final String typeName = (rt is Map && rt['typeName'] != null)
                ? rt['typeName'].toString()
                : 'Tiêu chuẩn';

            final String desc = (item['description'] ?? (rt is Map ? rt['description'] : '') ?? '').toString();

            return {
              "_id": (item['_id'] ?? '').toString(),
              "RoomID": (item['_id'] ?? '').toString(),
              "RoomNumber": roomNum,
              "RoomTypeID": rt is Map ? (rt['_id'] ?? '').toString() : null,
              "RoomType": typeName,
              "Price": priceVal,
              "Status": (item['status'] ?? 'AVAILABLE').toString().toUpperCase(),
              "Floor": parsedFloor,
              "Description": desc,
              "ImageUrl": (cover != null && cover.isNotEmpty)
                  ? cover
                  : 'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=400&q=80',
            };
          }).toList();

          _availableFloors = floors.toList()..sort();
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

  // Lọc phòng theo Search + RoomType + Floor + Price + Status + Sort
  List<Map<String, dynamic>> _getFilteredRooms() {
    List<Map<String, dynamic>> result = _rooms.where((room) {
      // 1. Lọc theo Tìm kiếm
      final String query = _searchController.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        final String rNum = (room['RoomNumber'] ?? '').toString().toLowerCase();
        final String rType = (room['RoomType'] ?? '').toString().toLowerCase();
        if (!rNum.contains(query) && !rType.contains(query)) {
          return false;
        }
      }

      // 2. Lọc theo Loại phòng
      if (_selectedRoomTypeId != null && _selectedRoomTypeId!.isNotEmpty) {
        if (room['RoomTypeID'] != _selectedRoomTypeId) {
          return false;
        }
      }

      // 3. Lọc theo Tầng
      if (_selectedFloor != null) {
        if (room['Floor'] != _selectedFloor) {
          return false;
        }
      }

      // 4. Lọc theo Trạng thái
      if (_selectedStatusFilter != 'ALL') {
        if (room['Status'] != _selectedStatusFilter) {
          return false;
        }
      }

      // 5. Lọc theo Khoảng giá
      if (_selectedPriceIndices.isNotEmpty) {
        final double price = (room['Price'] as num?)?.toDouble() ?? 0.0;
        bool matchPrice = false;
        for (var index in _selectedPriceIndices) {
          final opt = _priceOptions[index];
          final double minVal = (opt['min'] as num).toDouble();
          final double maxVal = (opt['max'] as num).toDouble();
          if (price >= minVal && price <= maxVal) {
            matchPrice = true;
            break;
          }
        }
        if (!matchPrice) return false;
      }

      return true;
    }).toList();

    // 6. Sắp xếp danh sách (Sorting)
    if (_selectedSortBy == 'PRICE_ASC') {
      result.sort((a, b) => ((a['Price'] as num?) ?? 0).compareTo((b['Price'] as num?) ?? 0));
    } else if (_selectedSortBy == 'PRICE_DESC') {
      result.sort((a, b) => ((b['Price'] as num?) ?? 0).compareTo((a['Price'] as num?) ?? 0));
    } else if (_selectedSortBy == 'ROOM_DESC') {
      result.sort((a, b) => (b['RoomNumber'] ?? '').toString().compareTo((a['RoomNumber'] ?? '').toString()));
    } else {
      // DEFAULT: Số phòng tăng dần
      result.sort((a, b) => (a['RoomNumber'] ?? '').toString().compareTo((b['RoomNumber'] ?? '').toString()));
    }

    return result;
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

  void _resetFilters() {
    setState(() {
      _selectedRoomTypeId = null;
      _selectedFloor = null;
      _selectedStatusFilter = 'ALL';
      _selectedSortBy = 'DEFAULT';
      _selectedPriceIndices.clear();
      _searchController.clear();
    });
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
                          'Bộ lọc & Sắp xếp',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              _selectedRoomTypeId = null;
                              _selectedFloor = null;
                              _selectedStatusFilter = 'ALL';
                              _selectedSortBy = 'DEFAULT';
                              _selectedPriceIndices.clear();
                            });
                            setState(() {});
                          },
                          child: const Text('Đặt lại tất cả'),
                        ),
                      ],
                    ),
                    const Divider(),

                    // 1. SẮP XẾP THEO GIÁ & SỐ PHÒNG
                    const Text(
                      'Sắp xếp danh sách',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Mặc định (Số phòng)'),
                          selected: _selectedSortBy == 'DEFAULT',
                          onSelected: (val) {
                            setModalState(() => _selectedSortBy = 'DEFAULT');
                            setState(() {});
                          },
                        ),
                        ChoiceChip(
                          avatar: const Icon(Icons.arrow_upward, size: 16),
                          label: const Text('Giá thấp đến cao'),
                          selected: _selectedSortBy == 'PRICE_ASC',
                          selectedColor: Colors.blue.shade100,
                          onSelected: (val) {
                            setModalState(() => _selectedSortBy = 'PRICE_ASC');
                            setState(() {});
                          },
                        ),
                        ChoiceChip(
                          avatar: const Icon(Icons.arrow_downward, size: 16),
                          label: const Text('Giá cao đến thấp'),
                          selected: _selectedSortBy == 'PRICE_DESC',
                          selectedColor: Colors.blue.shade100,
                          onSelected: (val) {
                            setModalState(() => _selectedSortBy = 'PRICE_DESC');
                            setState(() {});
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 2. LỌC THEO TẦNG
                    const Text(
                      'Chọn tầng',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Tất cả tầng'),
                          selected: _selectedFloor == null,
                          onSelected: (val) {
                            setModalState(() => _selectedFloor = null);
                            setState(() {});
                          },
                        ),
                        ...(_availableFloors.isNotEmpty ? _availableFloors : [1, 2, 3, 4, 5]).map((f) {
                          final isSel = _selectedFloor == f;
                          return ChoiceChip(
                            label: Text('Tầng $f'),
                            selected: isSel,
                            onSelected: (val) {
                              setModalState(() => _selectedFloor = val ? f : null);
                              setState(() {});
                            },
                          );
                        }),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 3. HẠNG PHÒNG
                    const Text(
                      'Hạng phòng',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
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

                    // 4. TRẠNG THÁI (CHỈ KHI ĐÃ ĐĂNG NHẬP)
                    if (_isLoggedIn) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Trạng thái phòng',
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
                    ],

                    const SizedBox(height: 16),

                    // 5. KHOẢNG GIÁ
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
    final bool hasActiveFilter = (_selectedRoomTypeId != null && _selectedRoomTypeId!.isNotEmpty) ||
        _selectedFloor != null ||
        _selectedStatusFilter != 'ALL' ||
        _selectedSortBy != 'DEFAULT' ||
        _selectedPriceIndices.isNotEmpty ||
        _searchController.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách phòng'),
        leading: !_isLoggedIn
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Quay lại Trang chủ',
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  } else {
                    Navigator.pushReplacementNamed(context, '/');
                  }
                },
              )
            : null,
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: hasActiveFilter,
              child: const Icon(Icons.filter_list),
            ),
            tooltip: 'Bộ lọc & Sắp xếp',
            onPressed: _showFilterModal,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại',
            onPressed: _loadInitialData,
          ),
        ],
      ),
      drawer: _isLoggedIn ? const CustomerDrawer() : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Thanh tìm kiếm
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Tìm theo Số phòng (101, 201...) hoặc Hạng phòng...',
                      hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
                      prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
                      suffixIcon: _searchController.text.trim().isNotEmpty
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

                // THANH QUICK CHIPS LỌC NHANH CUỘN NGANG
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      // Chip Sort Giá tăng dần
                      FilterChip(
                        avatar: Icon(
                          Icons.arrow_upward,
                          size: 14,
                          color: _selectedSortBy == 'PRICE_ASC' ? Colors.white : Colors.blue.shade800,
                        ),
                        label: const Text('Giá tăng dần', style: TextStyle(fontSize: 11.5)),
                        selected: _selectedSortBy == 'PRICE_ASC',
                        selectedColor: Colors.blue.shade800,
                        labelStyle: TextStyle(
                          color: _selectedSortBy == 'PRICE_ASC' ? Colors.white : Colors.black87,
                          fontWeight: _selectedSortBy == 'PRICE_ASC' ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (val) {
                          setState(() => _selectedSortBy = val ? 'PRICE_ASC' : 'DEFAULT');
                        },
                      ),
                      const SizedBox(width: 8),

                      // Chip Sort Giá giảm dần
                      FilterChip(
                        avatar: Icon(
                          Icons.arrow_downward,
                          size: 14,
                          color: _selectedSortBy == 'PRICE_DESC' ? Colors.white : Colors.blue.shade800,
                        ),
                        label: const Text('Giá giảm dần', style: TextStyle(fontSize: 11.5)),
                        selected: _selectedSortBy == 'PRICE_DESC',
                        selectedColor: Colors.blue.shade800,
                        labelStyle: TextStyle(
                          color: _selectedSortBy == 'PRICE_DESC' ? Colors.white : Colors.black87,
                          fontWeight: _selectedSortBy == 'PRICE_DESC' ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (val) {
                          setState(() => _selectedSortBy = val ? 'PRICE_DESC' : 'DEFAULT');
                        },
                      ),
                      const SizedBox(width: 8),

                      // Chip Lọc Tầng
                      ...(_availableFloors.isNotEmpty ? _availableFloors : [1, 2, 3, 4, 5]).map((f) {
                        final isSel = _selectedFloor == f;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: FilterChip(
                            label: Text('Tầng $f', style: const TextStyle(fontSize: 11.5)),
                            selected: isSel,
                            selectedColor: Colors.indigo.shade700,
                            labelStyle: TextStyle(
                              color: isSel ? Colors.white : Colors.black87,
                              fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                            ),
                            onSelected: (val) {
                              setState(() => _selectedFloor = val ? f : null);
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                // Thanh hiển thị số lượng phòng & Nút xóa lọc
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
                      if (hasActiveFilter)
                        InkWell(
                          onTap: _resetFilters,
                          child: const Text(
                            'Xóa tất cả bộ lọc',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const Divider(height: 6),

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
                                'Không tìm thấy phòng nào phù hợp với bộ lọc.',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue.shade800,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                icon: const Icon(Icons.refresh, size: 16),
                                label: const Text('Đặt lại bộ lọc', style: TextStyle(color: Colors.white)),
                                onPressed: _resetFilters,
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
                                  .toUpperCase()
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
                                          Container(
                                            height: 140,
                                            width: double.infinity,
                                            color: Colors.grey.shade200,
                                            child: Image.network(
                                              room['ImageUrl'],
                                              height: 140,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  Container(
                                                height: 140,
                                                width: double.infinity,
                                                color: Colors.blueGrey.shade100,
                                                alignment: Alignment.center,
                                                child: const Icon(Icons.hotel, size: 40, color: Colors.blueGrey),
                                              ),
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
                                          // Badge Trạng thái: Chỉ hiện khi đã đăng nhập hoặc tag VIP
                                          if (_isLoggedIn)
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
                                            )
                                          else if (isVip)
                                            Positioned(
                                              top: 10,
                                              right: 10,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.amber.shade700,
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: const Text(
                                                  'VIP',
                                                  style: TextStyle(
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
                                                    backgroundColor: !_isLoggedIn
                                                        ? Colors.blue.shade800
                                                        : (isAvailable
                                                            ? Theme.of(context).primaryColor
                                                            : Colors.grey.shade400),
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
                                                    !_isLoggedIn
                                                        ? 'Xem chi tiết'
                                                        : (isAvailable
                                                            ? 'Đặt phòng'
                                                            : 'Đã có khách'),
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
