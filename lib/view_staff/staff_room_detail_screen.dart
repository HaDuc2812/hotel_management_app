import 'package:flutter/material.dart';
import '../../services/staff_service.dart';

class StaffRoomDetailScreen extends StatefulWidget {
  final Map<String, dynamic> roomData;

  const StaffRoomDetailScreen({super.key, required this.roomData});

  @override
  State<StaffRoomDetailScreen> createState() => _StaffRoomDetailScreenState();
}

class _StaffRoomDetailScreenState extends State<StaffRoomDetailScreen> {
  late Map<String, dynamic> _room;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _room = Map<String, dynamic>.from(widget.roomData);
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0đ';
    final num val =
        amount is num ? amount : (num.tryParse(amount.toString()) ?? 0);
    final formatted = val.toInt().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return '$formatted₫';
  }

  void _changeStatus(String newStatus) async {
    setState(() => _isLoading = true);
    final roomId = (_room['_id'] ?? _room['RoomID'] ?? '').toString();

    final result = await StaffService.updateRoomStatus(roomId, newStatus);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      setState(() {
        _room['Status'] = newStatus;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Cập nhật trạng thái thành công!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Cập nhật thất bại!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final String number = (_room['RoomNumber'] ?? _room['number'] ?? 'N/A').toString();
    final int floor = _room['Floor'] ?? _room['floor'] ?? 1;
    final String type = (_room['RoomType'] ?? _room['type'] ?? 'Tiêu chuẩn').toString();
    final String status = (_room['Status'] ?? _room['status'] ?? 'AVAILABLE').toString().toUpperCase();
    final num price = _room['Price'] ?? _room['price'] ?? 0;
    final int capacity = _room['Capacity'] ?? _room['capacity'] ?? 2;
    final String desc = (_room['Description'] ?? _room['description'] ?? '').toString();
    final activeB = _room['ActiveBooking'] as Map<String, dynamic>?;

    return Scaffold(
      appBar: AppBar(
        title: Text('Chi Tiết Phòng $number'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, true),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Thẻ tổng quan Phòng & Trạng thái
                  _buildStatusHeader(number, floor, type, status),
                  const SizedBox(height: 16),

                  // 2. Thông tin chi tiết phòng
                  _buildSectionTitle('Thông tin chi tiết phòng'),
                  Card(
                    elevation: 1.5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        children: [
                          _buildDetailRow(
                            Icons.payments_outlined,
                            'Giá niêm yết:',
                            '${_formatCurrency(price)} / đêm',
                          ),
                          const Divider(),
                          _buildDetailRow(
                            Icons.people_outline,
                            'Sức chứa tối đa:',
                            '$capacity người',
                          ),
                          const Divider(),
                          _buildDetailRow(
                            Icons.stairs_outlined,
                            'Vị trí:',
                            'Tầng $floor',
                          ),
                          if (desc.isNotEmpty) ...[
                            const Divider(),
                            _buildDetailRow(
                              Icons.info_outline,
                              'Mô tả phòng:',
                              desc,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Thông tin khách đang lưu trú (nếu phòng OCCUPIED)
                  if (status == 'OCCUPIED' && activeB != null) ...[
                    _buildSectionTitle('Thông tin khách đang lưu trú'),
                    Card(
                      color: Colors.red.shade50,
                      elevation: 1.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: Colors.red.shade200),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: Column(
                          children: [
                            _buildDetailRow(
                              Icons.person_outline,
                              'Tên khách hàng:',
                              activeB['customerName']?.toString() ?? 'Khách vãng lai',
                            ),
                            const Divider(),
                            _buildDetailRow(
                              Icons.phone_outlined,
                              'Số điện thoại:',
                              activeB['customerPhone']?.toString() ?? 'Chưa cập nhật',
                            ),
                            const Divider(),
                            _buildDetailRow(
                              Icons.login_outlined,
                              'Ngày nhận phòng:',
                              (activeB['checkInDate']?.toString().split('T')[0]) ?? '',
                            ),
                            const Divider(),
                            _buildDetailRow(
                              Icons.logout_outlined,
                              'Ngày trả dự kiến:',
                              (activeB['checkOutDate']?.toString().split('T')[0]) ?? '',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // 4. Các nút thao tác nhanh
                  _buildActionButtons(context, status, number),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildStatusHeader(
    String number,
    int floor,
    String type,
    String status,
  ) {
    Color statusColor;
    String statusText;

    switch (status) {
      case 'OCCUPIED':
        statusColor = Colors.red.shade700;
        statusText = 'Đang có khách';
        break;
      case 'CLEANING':
        statusColor = Colors.orange.shade800;
        statusText = 'Đang dọn dẹp';
        break;
      case 'MAINTENANCE':
        statusColor = Colors.grey.shade700;
        statusText = 'Đang bảo trì';
        break;
      case 'AVAILABLE':
      default:
        statusColor = Colors.green.shade700;
        statusText = 'Phòng trống';
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withAlpha(20),
        border: Border.all(color: statusColor, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PHÒNG $number',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Hạng phòng: $type (Tầng $floor)',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
              ),
            ],
          ),
          Chip(
            label: Text(
              statusText,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            backgroundColor: statusColor,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2.0),
          child: Icon(icon, size: 18, color: Colors.blue.shade800),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    String status,
    String roomNumber,
  ) {
    if (status == 'OCCUPIED') {
      return SizedBox(
        width: double.infinity,
        height: 46,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.receipt_long),
          label: const Text(
            'LẬP HÓA ĐƠN & CHECK-OUT',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade700,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () async {
            final navigator = Navigator.of(context);
            final isDone = await navigator.pushNamed(
              '/staff/checkout-invoice',
              arguments: _room,
            );
            if (isDone == true) {
              navigator.pop(true);
            }
          },
        ),
      );
    } else if (status == 'AVAILABLE') {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.person_add),
              label: const Text(
                'TẠO ĐƠN NHẬN PHÒNG (WALK-IN)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                final navigator = Navigator.of(context);
                final isDone = await navigator.pushNamed(
                  '/staff/create-walkin',
                  arguments: _room,
                );
                if (isDone == true) {
                  navigator.pop(true);
                }
              },
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            icon: const Icon(Icons.build_outlined, size: 16),
            label: const Text('Chuyển sang trạng thái Bảo trì'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey.shade800,
              side: BorderSide(color: Colors.grey.shade400),
            ),
            onPressed: () => _changeStatus('MAINTENANCE'),
          ),
        ],
      );
    } else {
      // CLEANING hoặc MAINTENANCE
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.check_circle_outline),
              label: const Text(
                'XÁC NHẬN ĐÃ SẴN SÀNG (ĐỔI SANG TRỐNG)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => _changeStatus('AVAILABLE'),
            ),
          ),
          if (status == 'CLEANING') ...[
            const SizedBox(height: 8),
            OutlinedButton(
              child: const Text('Chuyển sang Bảo trì'),
              onPressed: () => _changeStatus('MAINTENANCE'),
            ),
          ],
        ],
      );
    }
  }
}
