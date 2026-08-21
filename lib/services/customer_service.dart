import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import 'auth_service.dart';

class CustomerService {
  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // [GET] /api/rooms - Danh sách phòng công khai
  static Future<Map<String, dynamic>> getPublicRooms({
    String? roomTypeId,
    String? status,
  }) async {
    try {
      String query = '';
      if (roomTypeId != null && roomTypeId.isNotEmpty) {
        query += 'roomTypeId=$roomTypeId&';
      }
      if (status != null && status.isNotEmpty) {
        query += 'status=$status&';
      }

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/rooms?$query'),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi tải danh sách phòng'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  // [GET] /api/rooms/featured - Danh sách phòng nổi bật
  static Future<Map<String, dynamic>> getFeaturedRooms() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/rooms/featured'),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi tải phòng nổi bật'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  // [GET] /api/rooms/types - Danh mục hạng phòng
  static Future<Map<String, dynamic>> getRoomTypes() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/rooms/types'),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi tải loại phòng'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  // [POST] /api/bookings - Đặt phòng trực tuyến
  static Future<Map<String, dynamic>> createBooking({
    required String roomId,
    required DateTime checkInDate,
    required DateTime checkOutDate,
    int? numberOfGuests,
    String? customerName,
    String? phone,
    String? identityCard,
    String? note,
    String paymentMethod = 'CASH',
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/bookings'),
        headers: headers,
        body: jsonEncode({
          'roomId': roomId,
          'checkInDate': checkInDate.toIso8601String(),
          'checkOutDate': checkOutDate.toIso8601String(),
          if (numberOfGuests != null) 'numberOfGuests': numberOfGuests,
          if (customerName != null) 'customerName': customerName,
          if (phone != null) 'phone': phone,
          if (identityCard != null) 'identityCard': identityCard,
          if (note != null) 'note': note,
          'paymentMethod': paymentMethod,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 && data['success'] == true) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Đặt phòng thất bại'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  // [GET] /api/bookings/my-bookings - Lịch sử đặt phòng của tôi
  static Future<Map<String, dynamic>> getMyBookings() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/bookings/my-bookings'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi tải lịch sử đặt phòng'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  // [PUT] /api/bookings/:id/cancel - Hủy đơn đặt phòng
  static Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}/bookings/$bookingId/cancel'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Hủy đơn thất bại'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  // [GET] /api/bookings/check-availability - Kiểm tra thời gian thực phòng trống
  static Future<Map<String, dynamic>> checkAvailability({
    required String roomId,
    required DateTime checkInDate,
    required DateTime checkOutDate,
  }) async {
    try {
      final query = 'roomId=$roomId&checkIn=${checkInDate.toIso8601String()}&checkOut=${checkOutDate.toIso8601String()}';
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/bookings/check-availability?$query'),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'available': data['available'] == true,
          'message': data['message'] ?? '',
        };
      }
      return {
        'success': false,
        'available': false,
        'message': data['message'] ?? 'Lỗi kiểm tra tình trạng phòng',
      };
    } catch (e) {
      return {
        'success': false,
        'available': false,
        'message': 'Không thể kết nối máy chủ: $e',
      };
    }
  }
}
