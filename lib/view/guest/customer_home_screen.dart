import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/customer_service.dart';
import 'customer_drawer.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  bool _isLoading = true;
  bool _isLoggedIn = false;
  Map<String, dynamic>? _currentUser;
  Map<String, dynamic>? _activeBooking;
  List<Map<String, dynamic>> _featuredRooms = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    final loggedIn = await AuthService.isLoggedIn();
    Map<String, dynamic>? user;
    Map<String, dynamic>? active;

    if (loggedIn) {
      user = await AuthService.getCurrentUser();
      final bookingsRes = await CustomerService.getMyBookings();
      if (bookingsRes['success'] == true) {
        final List list = bookingsRes['data'] ?? [];
        final foundActive = list.firstWhere(
          (b) => b['status'] == 'CHECKED_IN' || b['status'] == 'CONFIRMED',
          orElse: () => null,
        );
        if (foundActive != null) {
          active = Map<String, dynamic>.from(foundActive as Map);
        }
      }
    }

    final featuredRes = await CustomerService.getFeaturedRooms();
    List<Map<String, dynamic>> featured = [];
    if (featuredRes['success'] == true) {
      final List list = featuredRes['data'] ?? [];
      featured = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }

    if (!mounted) return;
    setState(() {
      _isLoggedIn = loggedIn;
      _currentUser = user;
      _activeBooking = active;
      _featuredRooms = featured;
      _isLoading = false;
    });
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0 ₫';
    final n = num.tryParse(amount.toString()) ?? 0;
    return '${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} ₫';
  }

  String _formatDate(dynamic dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr.toString()).toLocal();
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return dateStr.toString();
    }
  }

  void _showLoginRequiredDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.lock_outline, color: Colors.blue),
            SizedBox(width: 8),
            Text('Yêu cầu đăng nhập', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Vui lòng đăng nhập để xem tình trạng phòng trống thực tế và tiến hành đặt phòng.',
          style: TextStyle(height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Để sau', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, '/login');
            },
            child: const Text('Đăng nhập ngay', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = _currentUser?['fullName'] ?? 'Quý Khách';

    return Scaffold(
      drawer: const CustomerDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white24,
              child: Icon(_isLoggedIn ? Icons.person : Icons.person_outline, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isLoggedIn ? 'Xin chào,' : 'Chào mừng đến khách sạn',
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
                Text(
                  _isLoggedIn ? userName : 'Khách vãng lai',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (!_isLoggedIn)
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              icon: const Icon(Icons.login, size: 18),
              label: const Text('Đăng nhập', style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () => Navigator.pushNamed(context, '/login'),
            )
          else
            IconButton(
              icon: const Icon(Icons.notifications_none),
              onPressed: () {},
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Banner quảng cáo & tìm phòng nhanh
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade900, Colors.indigo.shade600],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.shade900.withAlpha(50),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kỳ nghỉ đẳng cấp 5 sao ✨',
                            style: TextStyle(color: Colors.amber, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Trải nghiệm không gian nghỉ dưỡng sang trọng & tiện nghi',
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, height: 1.3),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.blue.shade900,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.search),
                            label: const Text('Xem danh sách phòng', style: TextStyle(fontWeight: FontWeight.bold)),
                            onPressed: () => Navigator.pushNamed(context, '/customer/rooms'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // BANNER PHÒNG ĐANG Ở HOẶC ĐÃ ĐẶT (NẾU CÓ)
                    if (_activeBooking != null) ...[
                      const Text(
                        'Đơn đặt phòng của bạn',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      _buildActiveBookingCard(_activeBooking!),
                      const SizedBox(height: 24),
                    ],

                    // TIỆN ÍCH KHÁCH SẠN
                    const Text(
                      'Dịch vụ tiện ích',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => Navigator.pushNamed(context, '/customer/rooms'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.blue.shade100),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: Colors.blue.shade100,
                                    child: Icon(Icons.hotel, color: Colors.blue.shade800, size: 22),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Đặt phòng', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                                        SizedBox(height: 2),
                                        Text('Xem danh sách', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              if (!_isLoggedIn) {
                                _showLoginRequiredDialog();
                              } else {
                                Navigator.pushNamed(context, '/customer/my-bookings');
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.purple.shade50,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.purple.shade100),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: Colors.purple.shade100,
                                    child: Icon(Icons.receipt_long, color: Colors.purple.shade800, size: 22),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Lịch sử đơn', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                                        SizedBox(height: 2),
                                        Text('Đơn đặt của bạn', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // PHÒNG NỔI BẬT GỢI Ý
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Khám phá phòng nổi bật',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pushNamed(context, '/customer/rooms'),
                          child: const Text('Xem tất cả'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_featuredRooms.isEmpty)
                      const Center(child: Text('Đang cập nhật danh sách phòng...'))
                    else
                      ..._featuredRooms.map((room) => _buildFeaturedRoomCard(room)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildActiveBookingCard(Map<String, dynamic> booking) {
    final room = booking['roomId'];
    final roomNumber = room is Map ? room['roomNumber'] : '---';
    final roomType = room is Map && room['roomTypeId'] is Map ? room['roomTypeId']['typeName'] : 'Tiêu chuẩn';
    final status = (booking['status'] ?? 'CONFIRMED').toString();
    final isInHouse = status == 'CHECKED_IN';

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: Colors.blue.shade900,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isInHouse ? Colors.green : Colors.amber.shade800,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isInHouse ? '🟢 Đang lưu trú' : '📅 Đã xác nhận (Sắp tới)',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  _formatCurrency(booking['totalAmount'] ?? booking['totalPrice']),
                  style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Phòng $roomNumber - $roomType',
              style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Lưu trú: ${_formatDate(booking['checkInDate'])} ➔ ${_formatDate(booking['checkOutDate'])}',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => Navigator.pushNamed(context, '/customer/my-bookings'),
                child: const Text('Xem chi tiết đơn'),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildFeaturedRoomCard(Map<String, dynamic> raw) {
    final rt = raw['roomTypeId'];
    final roomTypeName = rt is Map ? (rt['typeName'] ?? 'Tiêu chuẩn') : 'Tiêu chuẩn';
    final price = raw['price'] ?? (rt is Map ? rt['basePrice'] ?? 500000 : 500000);
    final roomNumber = raw['roomNumber'] ?? '---';
    final images = raw['images'] as List?;
    String? cover;
    if (images != null && images.isNotEmpty) {
      cover = images[0]?.toString();
    } else if (rt is Map && rt['imageUrl'] != null) {
      cover = rt['imageUrl']?.toString();
    }

    final imageUrl = cover ??
        'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=400&q=80';

    final mappedRoom = {
      "_id": raw['_id']?.toString() ?? '',
      "RoomID": raw['_id']?.toString() ?? '',
      "RoomNumber": roomNumber,
      "RoomType": roomTypeName,
      "Price": price,
      "Status": (raw['status'] ?? 'AVAILABLE').toString().toUpperCase(),
      "Floor": raw['floor'] ?? 1,
      "Description": raw['description'] ?? '',
      "ImageUrl": imageUrl,
    };

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            '/customer/room-details',
            arguments: mappedRoom,
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 150,
              width: double.infinity,
              color: Colors.grey.shade200,
              child: Image.network(
                imageUrl,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 150,
                  width: double.infinity,
                  color: Colors.blueGrey.shade100,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.hotel, size: 44, color: Colors.blueGrey.shade400),
                      const SizedBox(height: 6),
                      Text(
                        'Phòng $roomTypeName',
                        style: TextStyle(
                          color: Colors.blueGrey.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Phòng $roomNumber - $roomTypeName',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_formatCurrency(price)} / đêm',
                        style: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/customer/room-details',
                        arguments: mappedRoom,
                      );
                    },
                    child: const Text('Xem ngay', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
