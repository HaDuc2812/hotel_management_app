import 'package:flutter/material.dart';
import 'package:hotel_manager/auth/login_screen.dart';
import 'package:hotel_manager/auth/register_screen.dart';
import 'package:hotel_manager/home_screen.dart';
import 'package:hotel_manager/view/guest/booking_confirmation_screen.dart';
import 'package:hotel_manager/view/guest/booking_form_screen.dart';
import 'package:hotel_manager/view/guest/my_booking_screen.dart';
import 'package:hotel_manager/view/guest/payment_screen.dart';
import 'package:hotel_manager/view/guest/room_detail_screen.dart';
import 'package:hotel_manager/view/guest/room_list_screen.dart';
import 'package:hotel_manager/view_admin/admin_account_detail.dart';
import 'package:hotel_manager/view_admin/admin_add_room.dart';
import 'package:hotel_manager/view_admin/admin_booking_detail_screen.dart';
import 'package:hotel_manager/view_admin/admin_booking_screen.dart';
import 'package:hotel_manager/view_admin/admin_dashboard_screen.dart';
import 'package:hotel_manager/view_admin/admin_edit_rooms.dart';
import 'package:hotel_manager/view_admin/admin_room_detail_screen.dart';
import 'package:hotel_manager/view_admin/admin_rooms_screen.dart';
import 'package:hotel_manager/view_admin/admin_update_account.dart';
import 'package:hotel_manager/view_admin/admin_users_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Management App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: false,
      ),
      
      // TODO: BACKEND - Kiểm tra Token/Role người dùng để điều hướng màn hình khởi chạy phù hợp
      // Ví dụ: Nếu đã login -> Customer/Admin Dashboard, nếu chưa -> GuestHomeScreen
      initialRoute: '/',

      routes: {
        // 1. GUEST FLOW (Chưa đăng nhập)
        '/': (context) => const HomepageScreen(),
        
        // TODO: BACKEND - Thêm screen Login & Register tại đây
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),

        // 2. CUSTOMER FLOW (Khách hàng)
        '/customer/rooms': (context) => const RoomsListScreen(),
        '/customer/room-details': (context) => const RoomDetailsScreen(),
        '/customer/booking-form': (context) => const BookingFormScreen(),
        '/customer/payment': (context) => const PaymentScreen(),
        '/customer/booking-confirmation': (context) => const BookingConfirmationScreen(),
        '/customer/my-bookings': (context) => const MyBookingsScreen(),

        // 3. ADMIN FLOW (Quản trị viên)
        '/admin/dashboard': (context) => const AdminDashboardScreen(),
        '/admin/rooms': (context) => const AdminRoomsScreen(),
        '/admin/bookings': (context) => const AdminBookingsScreen(),
        '/admin/users': (context) => const AdminUsersScreen(),
        '/admin/rooms/add': (context) => const AdminAddRoomScreen(),
        '/admin/rooms/edit': (context) => const AdminEditRoomScreen(),
        '/admin/users/detail': (context) => const AdminAccountDetailScreen(),
        '/admin/users/update': (context) => const AdminUpdateAccountScreen(),
        '/admin/bookings/detail': (context) => const AdminBookingDetailScreen(),
        '/admin/rooms/detail': (context) => const AdminRoomDetailScreen(),
      },
    );
  }
}