import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConstants {
  // Tự động nhận diện nền tảng để trỏ đúng IP Backend:
  // - Chrome Web / Windows Desktop: http://localhost:5000/api
  // - Android Emulator: http://10.0.2.2:5000/api
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000/api';
    } else if (Platform.isAndroid) {
      return 'http://10.0.2.2:5000/api';
    } else {
      return 'http://localhost:5000/api';
    }
  }

  // Auth Endpoints
  static String get loginUrl => '$baseUrl/auth/login';
  static String get registerUrl => '$baseUrl/auth/register';
  static String get meUrl => '$baseUrl/auth/me';
}
