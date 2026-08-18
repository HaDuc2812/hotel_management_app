import 'package:flutter/material.dart';

class HomepageScreen extends StatefulWidget {
  const HomepageScreen({super.key});

  @override
  State<HomepageScreen> createState() => _HomepageScreenState();
}

class _HomepageScreenState extends State<HomepageScreen> {
  List<Map<String, dynamic>> _featuredRooms = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchFeaturedRooms();
  }

  void _fetchFeaturedRooms() async {
    setState(() => _isLoading = true);

    // TODO: BACKEND - Call API: GET /api/v1/public/featured-rooms
    // Expected response format:
    // [
    //   {"RoomID": 1, "RoomNumber": "101", "Price": 500000, "TypeName": "Deluxe Room", "Rating": 4.8}
    // ]

    await Future.delayed(const Duration(milliseconds: 300)); // Demo delay
    setState(() {
      _featuredRooms = [
        {
          "RoomID": 1,
          "RoomNumber": "101",
          "Price": 500000,
          "TypeName": "Deluxe Room",
          "Rating": 4.8,
        },
        {
          "RoomID": 2,
          "RoomNumber": "201",
          "Price": 1200000,
          "TypeName": "Suite VIP",
          "Rating": 5.0,
        },
        {
          "RoomID": 3,
          "RoomNumber": "102",
          "Price": 750000,
          "TypeName": "Family Room",
          "Rating": 4.6,
        },
      ];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hotel Booking',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/login'),
            child: const Text(
              'Đăng nhập',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
            onPressed: () => Navigator.pushNamed(context, '/register'),
            child: const Text('Đăng ký', style: TextStyle(color: Colors.black)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Hero & Tìm kiếm nhanh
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
                    color: Colors.black.withOpacity(0.4),
                    padding: const EdgeInsets.all(20),
                    alignment: Alignment.centerLeft,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tìm không gian nghỉ dưỡng lý tưởng',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Trải nghiệm dịch vụ đẳng cấp với giá tốt nhất',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Nút Khám Phá Tất Cả Phòng
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Card(
                elevation: 3,
                child: ListTile(
                  leading: const Icon(
                    Icons.search,
                    size: 30,
                    color: Colors.blue,
                  ),
                  title: const Text(
                    'Khám phá toàn bộ phòng',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Xem danh sách phòng trống và giá chi tiết',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => Navigator.pushNamed(context, '/customer/rooms'),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Danh sách phòng nổi bật
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Phòng nổi bật',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/customer/rooms'),
                    child: const Text('Xem thêm'),
                  ),
                ],
              ),
            ),

            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: _featuredRooms.length,
                      itemBuilder: (context, index) {
                        final room = _featuredRooms[index];
                        return Container(
                          width: 200,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          child: Card(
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
                                  // TODO: BACKEND - Dynamic room cover image
                                  Image.network(
                                    'https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=400&q=80',
                                    height: 110,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${room['TypeName']} (${room['RoomNumber']})',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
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
                                              ' ${room['Rating']}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${room['Price']} VNĐ/đêm',
                                          style: TextStyle(
                                            color: Theme.of(
                                              context,
                                            ).primaryColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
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

            const SizedBox(height: 20),

            // Banner CTA Đăng ký tài khoản
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.card_giftcard, size: 40, color: Colors.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Đăng ký tài khoản mới',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          'Đăng nhập để tích điểm và nhận ưu đãi đặt phòng đặc biệt.',
                          style: TextStyle(fontSize: 12, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/register'),
                    child: const Text('Đăng ký'),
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
