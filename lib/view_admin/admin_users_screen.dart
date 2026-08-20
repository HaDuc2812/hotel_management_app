import 'package:flutter/material.dart';
import 'package:hotel_manager/view_admin/admin_drawer.dart';
import '../../services/admin_service.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  void _fetchUsers() async {
    setState(() => _isLoading = true);

    final result = await AdminService.getUsers();

    if (!mounted) return;

    setState(() {
      if (result['success'] == true) {
        final List list = result['data'] ?? [];
        _users = list.map((item) {
          final role = item['roleId'];
          final createdAtStr = item['createdAt'] != null
              ? item['createdAt'].toString().split('T')[0]
              : '';
          return {
            "_id": item['_id'],
            "UserID": item['_id'],
            "FullName": item['fullName'] ?? '',
            "Email": item['email'] ?? '',
            "Phone": item['phone'] ?? '',
            "Address": item['address'] ?? '',
            "AvatarUrl": item['avatarUrl'] ?? '',
            "Role":
                role is Map ? (role['roleName'] ?? 'CUSTOMER') : 'CUSTOMER',
            "Status": "Active",
            "CreatedAt": createdAtStr,
          };
        }).toList();
      } else {
        _users = [];
      }
      _isLoading = false;
    });
  }

  // Helper lọc danh sách người dùng theo Role
  List<Map<String, dynamic>> _getFilteredUsers(String filterRole) {
    if (filterRole == 'ALL') return _users;
    return _users
        .where((u) =>
            (u['Role'] ?? '').toString().toUpperCase() ==
            filterRole.toUpperCase())
        .toList();
  }

  // Lấy màu sắc tên tài khoản theo Role
  Color _getUserNameColor(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN':
        return Colors.red.shade700; // Màu đỏ / hồng nổi bật cho Admin
      case 'STAFF':
        return const Color(0xFF0288D1); // Màu xanh Sky Blue tươi sáng, rõ nét, không bị chìm
      case 'CUSTOMER':
      default:
        return Colors.black87; // Màu đen bình thường cho Customer
    }
  }

  // Lấy màu nền Avatar theo Role
  Color _getAvatarBgColor(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN':
        return Colors.red.shade100;
      case 'STAFF':
        return Colors.lightBlue.shade50; // Nền xanh nhạt sáng sủa
      case 'CUSTOMER':
      default:
        return Colors.grey.shade200;
    }
  }

  // Lấy icon theo Role
  Widget _getRoleBadge(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.red.shade300),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.shield, size: 12, color: Colors.red),
              const SizedBox(width: 2),
              Text(
                'ADMIN',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      case 'STAFF':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.lightBlue.shade50,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.lightBlue.shade300),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.badge, size: 12, color: Color(0xFF0288D1)),
              const SizedBox(width: 2),
              Text(
                'STAFF',
                style: const TextStyle(
                  color: Color(0xFF0288D1),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      case 'CUSTOMER':
      default:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Text(
            'Khách hàng',
            style: TextStyle(
              color: Colors.grey.shade800,
              fontSize: 10,
            ),
          ),
        );
    }
  }

  Widget _buildUserList(List<Map<String, dynamic>> userList) {
    if (userList.isEmpty) {
      return const Center(
        child: Text(
          'Không có tài khoản nào trong mục này.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _fetchUsers(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: userList.length,
        itemBuilder: (context, index) {
          final user = userList[index];
          final role = (user['Role'] ?? 'CUSTOMER').toString();
          final nameColor = _getUserNameColor(role);
          final avatarBg = _getAvatarBgColor(role);

          return Card(
            elevation: 1.5,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              leading: CircleAvatar(
                radius: 24,
                backgroundColor: avatarBg,
                child: Text(
                  (user['FullName'] ?? 'U')[0].toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: nameColor,
                  ),
                ),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      user['FullName'] ?? '',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: nameColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _getRoleBadge(role),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user['Email'] ?? '',
                      style: const TextStyle(fontSize: 13),
                    ),
                    if (user['Phone'] != null &&
                        user['Phone'].toString().isNotEmpty)
                      Text(
                        'SĐT: ${user['Phone']}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.grey),
              onTap: () async {
                final isUpdated = await Navigator.pushNamed(
                  context,
                  '/admin/users/detail',
                  arguments: user,
                );

                if (isUpdated == true) {
                  _fetchUsers();
                }
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customerCount = _getFilteredUsers('CUSTOMER').length;
    final staffCount = _getFilteredUsers('STAFF').length;
    final adminCount = _getFilteredUsers('ADMIN').length;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quản lý người dùng'),
          bottom: TabBar(
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Tất cả (${_users.length})'),
              Tab(text: 'Khách hàng ($customerCount)'),
              Tab(text: 'Nhân viên ($staffCount)'),
              Tab(text: 'Quản trị ($adminCount)'),
            ],
          ),
        ),
        drawer: const AdminDrawer(),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _buildUserList(_getFilteredUsers('ALL')),
                  _buildUserList(_getFilteredUsers('CUSTOMER')),
                  _buildUserList(_getFilteredUsers('STAFF')),
                  _buildUserList(_getFilteredUsers('ADMIN')),
                ],
              ),
      ),
    );
  }
}
