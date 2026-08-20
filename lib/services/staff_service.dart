import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/api_constants.dart';

class StaffService {
  // Lấy Bearer Token từ SharedPreferences
  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // 1. Thống kê Dashboard Staff
  static Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/staff/stats'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi tải thống kê'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  // 2. Lấy sơ đồ 48 phòng kèm thông tin booking active
  static Future<Map<String, dynamic>> getRooms({
    int? floor,
    String? status,
    String? roomTypeId,
  }) async {
    try {
      final headers = await _getHeaders();
      String query = '';
      if (floor != null && floor > 0) query += 'floor=$floor&';
      if (status != null && status.isNotEmpty && status != 'ALL') {
        query += 'status=$status&';
      }
      if (roomTypeId != null && roomTypeId.isNotEmpty) {
        query += 'roomTypeId=$roomTypeId&';
      }

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/staff/rooms?$query'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi tải sơ đồ phòng'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  // 3. Đổi trạng thái phòng nhanh (AVAILABLE, CLEANING, MAINTENANCE, OCCUPIED)
  static Future<Map<String, dynamic>> updateRoomStatus(
    String roomId,
    String status,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}/staff/rooms/$roomId/status'),
        headers: headers,
        body: jsonEncode({'status': status}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Cập nhật thất bại'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  // 4. Lấy thông tin đơn đặt phòng đang lưu trú của 1 phòng
  static Future<Map<String, dynamic>> getRoomActiveBooking(String roomId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/staff/room-active-booking/$roomId'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Không tìm thấy đơn'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  // 5. Tạo đơn Walk-in trực tiếp tại quầy
  static Future<Map<String, dynamic>> createWalkinBooking({
    required String roomId,
    required String customerName,
    String? phone,
    String? identityCard,
    required String checkInDate,
    required String checkOutDate,
    required num totalAmount,
    num? depositAmount,
    String? paymentMethod,
    String? note,
    String? status,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/staff/walkin'),
        headers: headers,
        body: jsonEncode({
          'roomId': roomId,
          'customerName': customerName,
          'phone': phone ?? '',
          'identityCard': identityCard ?? '',
          'checkInDate': checkInDate,
          'checkOutDate': checkOutDate,
          'totalAmount': totalAmount,
          'depositAmount': depositAmount ?? totalAmount,
          'paymentMethod': paymentMethod ?? 'CASH',
          'note': note ?? '',
          'status': status ?? 'CONFIRMED',
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 && data['success'] == true) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi tạo đơn'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  // 6. Check-out trả phòng & xuất hóa đơn
  static Future<Map<String, dynamic>> checkoutBooking({
    required String bookingId,
    required num finalAmount,
    List<dynamic>? additionalCharges,
    String? paymentMethod,
    String? note,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/staff/checkout'),
        headers: headers,
        body: jsonEncode({
          'bookingId': bookingId,
          'finalAmount': finalAmount,
          'additionalCharges': additionalCharges ?? [],
          'paymentMethod': paymentMethod ?? 'CASH',
          'note': note ?? '',
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi trả phòng'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }
}
