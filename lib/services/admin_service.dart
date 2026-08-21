import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/api_constants.dart';

class AdminService {
  // Helper lấy Header kèm JWT Token
  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ==========================================================================
  // 1. DASHBOARD STATS
  // ==========================================================================
  static Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/admin/dashboard-stats'),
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

  // ==========================================================================
  // 2. ROOM TYPES & ROOMS
  // ==========================================================================
  static Future<Map<String, dynamic>> getRoomTypes() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/admin/room-types'),
        headers: headers,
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

  static Future<Map<String, dynamic>> createRoomType({
    required String typeName,
    required num basePrice,
    int? capacity,
    String? description,
    String? imageUrl,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/admin/room-types'),
        headers: headers,
        body: jsonEncode({
          'typeName': typeName,
          'basePrice': basePrice,
          'capacity': capacity ?? 2,
          'description': description ?? '',
          'imageUrl': imageUrl ?? '',
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 && data['success'] == true) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi thêm loại phòng'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateRoomType({
    required String id,
    String? typeName,
    num? basePrice,
    int? capacity,
    String? description,
    String? imageUrl,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}/admin/room-types/$id'),
        headers: headers,
        body: jsonEncode({
          if (typeName != null) 'typeName': typeName,
          if (basePrice != null) 'basePrice': basePrice,
          if (capacity != null) 'capacity': capacity,
          if (description != null) 'description': description,
          if (imageUrl != null) 'imageUrl': imageUrl,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi cập nhật loại phòng'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteRoomType(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}/admin/room-types/$id'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi xóa loại phòng'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  static Future<Map<String, dynamic>> getRooms({String? status, String? roomTypeId}) async {
    try {
      final headers = await _getHeaders();
      String query = '';
      if (status != null && status.isNotEmpty) query += 'status=$status&';
      if (roomTypeId != null && roomTypeId.isNotEmpty) query += 'roomTypeId=$roomTypeId&';

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/admin/rooms?$query'),
        headers: headers,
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

  static Future<Map<String, dynamic>> getRoomById(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/admin/rooms/$id'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Không tìm thấy phòng'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  static Future<Map<String, dynamic>> addRoom({
    required String roomNumber,
    required String roomTypeId,
    required double price,
    required String status,
    String? description,
    String? imageUrl,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/admin/rooms'),
        headers: headers,
        body: jsonEncode({
          'roomNumber': roomNumber,
          'roomTypeId': roomTypeId,
          'price': price,
          'status': status,
          'description': description ?? '',
          'imageUrl': imageUrl ?? '',
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Thêm phòng thất bại'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateRoom({
    required String id,
    String? roomNumber,
    String? roomTypeId,
    double? price,
    String? status,
    String? description,
  }) async {
    try {
      final headers = await _getHeaders();
      final body = <String, dynamic>{};
      if (roomNumber != null) body['roomNumber'] = roomNumber;
      if (roomTypeId != null) body['roomTypeId'] = roomTypeId;
      if (price != null) body['price'] = price;
      if (status != null) body['status'] = status;
      if (description != null) body['description'] = description;

      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}/admin/rooms/$id'),
        headers: headers,
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Cập nhật thất bại'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteRoom(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}/admin/rooms/$id'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Xóa phòng thất bại'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  // ==========================================================================
  // 3. BOOKINGS MANAGEMENT
  // ==========================================================================
  static Future<Map<String, dynamic>> getBookings({String? status}) async {
    try {
      final headers = await _getHeaders();
      String query = (status != null && status.isNotEmpty) ? '?status=$status' : '';
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/admin/bookings$query'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi tải đơn đặt phòng'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateBookingStatus(String id, String status) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}/admin/bookings/$id/status'),
        headers: headers,
        body: jsonEncode({'status': status}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Đổi trạng thái thất bại'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  // ==========================================================================
  // 4. USERS & ROLES MANAGEMENT
  // ==========================================================================
  static Future<Map<String, dynamic>> getUsers({String? role}) async {
    try {
      final headers = await _getHeaders();
      String query = (role != null && role.isNotEmpty) ? '?role=$role' : '';
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/admin/users$query'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi tải danh sách người dùng'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  static Future<Map<String, dynamic>> getUserById(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/admin/users/$id'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Không tìm thấy người dùng'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  static Future<Map<String, dynamic>> getRoles() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/admin/roles'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Lỗi tải danh sách vai trò'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateUser({
    required String id,
    String? fullName,
    String? phone,
    String? address,
    String? roleName,
  }) async {
    try {
      final headers = await _getHeaders();
      final body = <String, dynamic>{};
      if (fullName != null) body['fullName'] = fullName;
      if (phone != null) body['phone'] = phone;
      if (address != null) body['address'] = address;
      if (roleName != null) body['roleName'] = roleName;

      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}/admin/users/$id'),
        headers: headers,
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Cập nhật tài khoản thất bại'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteUser(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}/admin/users/$id'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Xóa tài khoản thất bại'};
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối máy chủ: $e'};
    }
  }
}
