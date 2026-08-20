import 'package:flutter/material.dart';
import 'package:hotel_manager/view_admin/admin_drawer.dart';
import '../../services/admin_service.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  List<Map<String, dynamic>> _bookings = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  void _fetchBookings() async {
    setState(() => _isLoading = true);

    final result = await AdminService.getBookings();

    if (!mounted) return;

    setState(() {
      if (result['success'] == true) {
        final List list = result['data'] ?? [];
        _bookings = list.map((item) {
          final user = item['userId'];
          final room = item['roomId'];
          final roomType = (room is Map) ? room['roomTypeId'] : null;

          String checkInStr = '';
          String checkOutStr = '';
          if (item['checkInDate'] != null) {
            try {
              final dt = DateTime.parse(item['checkInDate'].toString()).toLocal();
              checkInStr = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
            } catch (_) {
              checkInStr = item['checkInDate'].toString().split('T')[0];
            }
          }
          if (item['checkOutDate'] != null) {
            try {
              final dt = DateTime.parse(item['checkOutDate'].toString()).toLocal();
              checkOutStr = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
            } catch (_) {
              checkOutStr = item['checkOutDate'].toString().split('T')[0];
            }
          }

          String custName = 'Khách vãng lai';
          String custEmail = '';
          String custPhone = '';

          final formName = item['customerName']?.toString().trim();
          final formPhone = item['phone']?.toString().trim();

          if (formName != null && formName.isNotEmpty) {
            custName = formName;
          } else if (user is Map && user['fullName'] != null && user['fullName'].toString().trim().isNotEmpty) {
            custName = user['fullName'].toString().trim();
          }

          if (formPhone != null && formPhone.isNotEmpty) {
            custPhone = formPhone;
          } else if (user is Map && user['phone'] != null) {
            custPhone = user['phone'].toString().trim();
          }

          if (user is Map && user['email'] != null) {
            custEmail = user['email'].toString().trim();
          }

          String rNum = '';
          String rTypeName = 'Tiêu chuẩn';
          if (room is Map) {
            rNum = (room['roomNumber'] ?? '').toString();
            if (roomType is Map) {
              rTypeName = (roomType['typeName'] ?? 'Tiêu chuẩn').toString();
            }
          }

          return {
            "_id": item['_id']?.toString() ?? '',
            "BookingID": item['_id']?.toString() ?? '',
            "CustomerName": custName,
            "CustomerEmail": custEmail,
            "CustomerPhone": custPhone,
            "RoomNumber": rNum,
            "RoomType": rTypeName,
            "CheckIn": checkInStr,
            "CheckOut": checkOutStr,
            "TotalPrice": item['totalAmount'] ?? 0,
            "Status": (item['status'] ?? 'PENDING').toString().toUpperCase(),
            "Note": item['note']?.toString() ?? '',
          };
        }).toList();
      } else {
        _bookings = [];
      }
      _isLoading = false;
    });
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

  // Lấy màu sắc theo trạng thái đơn
  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'CONFIRMED':
        return Colors.blue;
      case 'CHECKED_IN':
        return Colors.green;
      case 'CHECKED_OUT':
        return Colors.purple;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Tên tiếng Việt của trạng thái
  String _getStatusName(String status) {
    switch (status) {
      case 'PENDING':
        return 'Chờ duyệt';
      case 'CONFIRMED':
        return 'Đã xác nhận';
      case 'CHECKED_IN':
        return 'Đang ở';
      case 'CHECKED_OUT':
        return 'Đã trả phòng';
      case 'CANCELLED':
        return 'Đã hủy';
      default:
        return status;
    }
  }

  // Lọc đơn theo Tab trạng thái và Tìm kiếm
  List<Map<String, dynamic>> _getFilteredBookings(String? statusFilter) {
    return _bookings.where((b) {
      // 1. Lọc theo trạng thái
      final matchStatus = (statusFilter == null || statusFilter == 'ALL')
          ? true
          : b['Status'] == statusFilter;

      // 2. Lọc theo từ khóa tìm kiếm (Tên khách, SĐT, Số phòng)
      if (_searchQuery.trim().isEmpty) return matchStatus;

      final query = _searchQuery.toLowerCase().trim();
      final name = (b['CustomerName'] ?? '').toString().toLowerCase();
      final phone = (b['CustomerPhone'] ?? '').toString().toLowerCase();
      final room = (b['RoomNumber'] ?? '').toString().toLowerCase();

      final matchQuery =
          name.contains(query) || phone.contains(query) || room.contains(query);

      return matchStatus && matchQuery;
    }).toList();
  }

  Widget _buildBookingList(List<Map<String, dynamic>> bookingList) {
    if (bookingList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Không tìm thấy đơn phù hợp với từ khóa'
                  : 'Không có đơn đặt phòng nào trong mục này.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _fetchBookings(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: bookingList.length,
        itemBuilder: (context, index) {
          final booking = bookingList[index];
          final status = (booking['Status'] ?? 'PENDING').toString();
          final statusColor = _getStatusColor(status);
          final idShort = (booking['BookingID'] ?? '').toString();
          final shortCode = idShort.length > 6
              ? idShort.substring(idShort.length - 6).toUpperCase()
              : idShort;

          final custName = (booking['CustomerName'] ?? 'Khách vãng lai').toString();
          final custPhone = (booking['CustomerPhone'] ?? '').toString();
          final roomNum = (booking['RoomNumber'] ?? '').toString();
          final roomType = (booking['RoomType'] ?? '').toString();
          final checkIn = (booking['CheckIn'] ?? '').toString();
          final checkOut = (booking['CheckOut'] ?? '').toString();

          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final isUpdated = await Navigator.pushNamed(
                  context,
                  '/admin/bookings/detail',
                  arguments: booking,
                );

                if (isUpdated == true) {
                  _fetchBookings();
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Mã đơn & Badge trạng thái
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.receipt_long,
                                size: 16,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Đơn #$shortCode',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withAlpha(25),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: statusColor.withAlpha(100),
                            ),
                          ),
                          child: Text(
                            _getStatusName(status),
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 18),

                    // Body: Thông tin Khách hàng & Phòng
                    Row(
                      children: [
                        const Icon(Icons.person, size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            custName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (custPhone.isNotEmpty)
                          Text(
                            custPhone,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    Row(
                      children: [
                        const Icon(Icons.meeting_room,
                            size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text(
                          'Phòng $roomNum',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          ' • $roomType',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text(
                          '$checkIn  →  $checkOut',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 18),

                    // Footer: Tổng tiền & Xem chi tiết
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tổng tiền',
                              style: TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                            Text(
                              _formatCurrency(booking['TotalPrice']),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              'Chi tiết',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue.shade700,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 12,
                              color: Colors.blue.shade700,
                            ),
                          ],
                        ),
                      ],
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
    final pendingCount = _getFilteredBookings('PENDING').length;
    final confirmedCount = _getFilteredBookings('CONFIRMED').length;
    final checkedInCount = _getFilteredBookings('CHECKED_IN').length;
    final checkedOutCount = _getFilteredBookings('CHECKED_OUT').length;
    final cancelledCount = _getFilteredBookings('CANCELLED').length;

    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quản lý đặt phòng'),
          bottom: TabBar(
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Tất cả (${_bookings.length})'),
              Tab(text: 'Chờ duyệt ($pendingCount)'),
              Tab(text: 'Đã xác nhận ($confirmedCount)'),
              Tab(text: 'Đang ở ($checkedInCount)'),
              Tab(text: 'Đã trả ($checkedOutCount)'),
              Tab(text: 'Đã hủy ($cancelledCount)'),
            ],
          ),
        ),
        drawer: const AdminDrawer(),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Thanh Search Bar
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    color: Colors.grey.shade50,
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Tìm theo Tên khách, SĐT, Số phòng...',
                        hintStyle:
                            const TextStyle(fontSize: 13, color: Colors.grey),
                        prefixIcon:
                            const Icon(Icons.search, size: 20, color: Colors.grey),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () =>
                                    setState(() => _searchQuery = ''),
                              )
                            : null,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 8),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      onChanged: (val) => setState(() => _searchQuery = val),
                    ),
                  ),

                  // TabBar Views
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildBookingList(_getFilteredBookings('ALL')),
                        _buildBookingList(_getFilteredBookings('PENDING')),
                        _buildBookingList(_getFilteredBookings('CONFIRMED')),
                        _buildBookingList(_getFilteredBookings('CHECKED_IN')),
                        _buildBookingList(_getFilteredBookings('CHECKED_OUT')),
                        _buildBookingList(_getFilteredBookings('CANCELLED')),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
