import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/api_constants.dart';

class AuthService {
  // 1. Gọi API Đăng nhập
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.loginUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        // Lưu Token và Thông tin User vào SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        final token = data['data']['token'];
        final user = data['data']['user'];

        await prefs.setString('jwt_token', token);
        await prefs.setString('user_id', user['id'] ?? '');
        await prefs.setString('user_name', user['fullName'] ?? '');
        await prefs.setString('user_email', user['email'] ?? '');
        await prefs.setString('user_phone', user['phone'] ?? '');
        await prefs.setString('user_role', user['role'] ?? 'CUSTOMER');

        return {'success': true, 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Đăng nhập thất bại!',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Không thể kết nối đến máy chủ Backend! (${e.toString()})',
      };
    }
  }

  // 2. Gọi API Đăng ký
  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.registerUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fullName': fullName,
          'email': email,
          'password': password,
          'phone': phone ?? '',
          'address': address ?? '',
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Đăng ký thất bại!',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Không thể kết nối đến máy chủ Backend!',
      };
    }
  }

  // 3. Lấy thông tin user đã lưu
  static Future<Map<String, String?>> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'token': prefs.getString('jwt_token'),
      'id': prefs.getString('user_id'),
      'name': prefs.getString('user_name'),
      'email': prefs.getString('user_email'),
      'phone': prefs.getString('user_phone'),
      'role': prefs.getString('user_role'),
    };
  }

  // 4. Lấy JWT Token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  // 5. Kiểm tra trạng thái đã đăng nhập chưa
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // 6. Lấy thông tin user hiện tại (Tự động đồng bộ từ Backend nếu thiếu trường)
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    if (token == null || token.isEmpty) return null;

    String? phone = prefs.getString('user_phone');
    String? name = prefs.getString('user_name');
    String? email = prefs.getString('user_email');
    String? id = prefs.getString('user_id');
    String? role = prefs.getString('user_role');

    // Nếu thiếu số điện thoại (do phiên đăng nhập cũ), gọi Backend /api/auth/me để cập nhật
    if (phone == null || phone.isEmpty) {
      try {
        final res = await http.get(
          Uri.parse('${ApiConstants.baseUrl}/auth/me'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
        if (res.statusCode == 200) {
          final body = jsonDecode(res.body);
          if (body['success'] == true && body['data'] != null) {
            final u = body['data'];
            phone = (u['phone'] ?? '').toString();
            name = (u['fullName'] ?? name ?? '').toString();
            email = (u['email'] ?? email ?? '').toString();
            id = (u['id'] ?? id ?? '').toString();
            role = (u['role'] ?? role ?? 'CUSTOMER').toString();

            if (phone.isNotEmpty) await prefs.setString('user_phone', phone);
            if (name.isNotEmpty) await prefs.setString('user_name', name);
            if (email.isNotEmpty) await prefs.setString('user_email', email);
            if (id.isNotEmpty) await prefs.setString('user_id', id);
            if (role.isNotEmpty) await prefs.setString('user_role', role);
          }
        }
      } catch (_) {}
    }

    return {
      'id': id ?? '',
      'fullName': name ?? '',
      'email': email ?? '',
      'phone': phone ?? '',
      'role': role ?? 'CUSTOMER',
    };
  }

  // 7. Đăng xuất
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
