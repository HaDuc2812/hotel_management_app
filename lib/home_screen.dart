import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'core/constants/api_constants.dart';

class HomepageScreen extends StatefulWidget {
  const HomepageScreen({super.key});

  @override
  State<HomepageScreen> createState() => _HomepageScreenState();
}

class _HomepageScreenState extends State<HomepageScreen> {
  List<Map<String, dynamic>> _featuredRooms = [];
  List<Map<String, dynamic>> _roomTypes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHomeData();
  }

  void _fetchHomeData() async {
    setState(() => _isLoading = true);

    try {
      // 1. Tải danh sách phòng nổi bật thật từ Backend MongoDB
      final featuredRes = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/rooms/featured'),
      );

      // 2. Tải danh mục loại phòng thật
      final typesRes = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/rooms/types'),
      );

      if (!mounted) return;

      List<Map<String, dynamic>> featuredList = [];
      List<Map<String, dynamic>> typesList = [];

      if (featuredRes.statusCode == 200) {
        final fData = jsonDecode(featuredRes.body);
        if (fData['success'] == true && fData['data'] is List) {
          final List list = fData['data'];
          featuredList = list.map((rawItem) {
            final item = Map<String, dynamic>.from(rawItem as Map);
            final rt = item['roomTypeId'];
            
            String? coverImg;
            if (item['images'] is List && (item['images'] as List).isNotEmpty) {
              coverImg = (item['images'] as List)[0]?.toString();
            } else if (rt is Map && rt['imageUrl'] != null) {
              coverImg = rt['imageUrl']?.toString();
            }

            return {
              "_id": item['_id']?.toString() ?? '',
              "RoomID": item['_id']?.toString() ?? '',
              "RoomNumber": item['roomNumber']?.toString() ?? '',
              "Price": item['price'] ?? 0,
              "TypeName": (rt is Map && rt['typeName'] != null)
                  ? rt['typeName'].toString()
                  : 'Tiêu chuẩn',
              "Rating": 4.9,
              "ImageUrl": coverImg ??
                  'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=400&q=80',
              "Status": item['status']?.toString() ?? 'AVAILABLE',
            };
          }).toList();
        }
      }

      if (typesRes.statusCode == 200) {
        final tData = jsonDecode(typesRes.body);
        if (tData['success'] == true && tData['data'] is List) {
          final List list = tData['data'];
          typesList = list
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
        }
      }

      setState(() {
        _featuredRooms = featuredList;
        _roomTypes = typesList;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.hotel_rounded, size: 24),
            SizedBox(width: 8),
            Text(
              'Hotel Luxury',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
        actions: [
          // Nút Đăng nhập bo viền hiện đại
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white70, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.login, size: 16),
              label: const Text(
                'Đăng nhập',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              onPressed: () => Navigator.pushNamed(context, '/login'),
            ),
          ),
          const SizedBox(width: 8),

          // Nút Đăng ký màu trắng nổi bật
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Theme.of(context).primaryColor,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.person_add_alt_1, size: 16),
              label: const Text(
                'Đăng ký',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              onPressed: () => Navigator.pushNamed(context, '/register'),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => _fetchHomeData(),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Banner Hero
                    Stack(
                      children: [
                        Container(
                          height: 220,
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: NetworkImage(
                                'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=1200&q=80',
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Container(
                            color: Colors.black.withAlpha(115),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                            alignment: Alignment.center,
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Tìm không gian nghỉ dưỡng lý tưởng',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    height: 1.3,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Trải nghiệm dịch vụ đẳng cấp với hệ thống phòng sang trọng',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Nút Khám Phá Toàn Bộ Phòng
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.search,
                              size: 24,
                              color: Colors.blue,
                            ),
                          ),
                          title: const Text(
                            'Khám phá toàn bộ phòng khách sạn',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: const Text(
                            'Xem tình trạng phòng trống và đặt phòng ngay',
                            style: TextStyle(fontSize: 12),
                          ),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 14),
                          onTap: () =>
                              Navigator.pushNamed(context, '/customer/rooms'),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Danh mục Loại phòng
                    if (_roomTypes.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Hạng phòng & Tiêu chuẩn',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 110,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: _roomTypes.length,
                          itemBuilder: (context, index) {
                            final rt = _roomTypes[index];
                            final isVip = (rt['typeName'] ?? '')
                                .toString()
                                .contains('VIP');

                            return Container(
                              width: 170,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              child: Card(
                                elevation: 1.5,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Icon(
                                            isVip
                                                ? Icons.star
                                                : Icons.king_bed_outlined,
                                            color: isVip
                                                ? Colors.amber
                                                : Colors.blue,
                                            size: 20,
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.blue.shade50,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              '${rt['capacity']} khách',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.blue.shade900,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        rt['typeName'] ?? '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        'Từ ${_formatCurrency(rt['basePrice'])}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.blue.shade700,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Danh sách phòng nổi bật thật từ Database
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Phòng nổi bật hôm nay',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, '/customer/rooms'),
                            child: const Text('Xem tất cả'),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(
                      height: 235,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _featuredRooms.length,
                        itemBuilder: (context, index) {
                          final room = _featuredRooms[index];
                          final isVip = (room['TypeName'] ?? '')
                              .toString()
                              .contains('VIP');

                          return Container(
                            width: 210,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            child: Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  '/customer/room-details',
                                  arguments: room,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Ảnh phòng thật từ Database
                                    Stack(
                                      children: [
                                        Container(
                                          height: 120,
                                          width: double.infinity,
                                          color: Colors.grey.shade200,
                                          child: Image.network(
                                            room['ImageUrl'],
                                            height: 120,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) =>
                                                Container(
                                              height: 120,
                                              width: double.infinity,
                                              color: Colors.blueGrey.shade100,
                                              alignment: Alignment.center,
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Icon(Icons.hotel, size: 36, color: Colors.blueGrey.shade400),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    room['TypeName'] ?? 'Phòng nghỉ',
                                                    style: TextStyle(
                                                      color: Colors.blueGrey.shade700,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 10.5,
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 8,
                                          left: 8,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withAlpha(160),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              'P.${room['RoomNumber']}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (isVip)
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.amber.shade700,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: const Text(
                                                'VIP',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            room['TypeName'],
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.star,
                                                color: Colors.amber,
                                                size: 14,
                                              ),
                                              Text(
                                                ' ${room['Rating']} (Đánh giá tốt)',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '${_formatCurrency(room['Price'])}/đêm',
                                            style: TextStyle(
                                              color: Colors.blue.shade700,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }
}
