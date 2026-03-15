import 'package:flutter/material.dart';
import 'package:project_coffee/theme/color.dart';
import '../../services/user_service.dart';



class AdminUserManagement extends StatefulWidget {
  const AdminUserManagement({super.key});

  @override
  State<AdminUserManagement> createState() => _AdminUserManagementState();
}

class _AdminUserManagementState extends State<AdminUserManagement> {
  final UserService userService = UserService();
  bool isLoading = true;
  List<Map<String, dynamic>> users = [];
  final String baseUrl = UserService().baseUrl;

  // Controllers per user
  Map<int, Map<String, TextEditingController>> controllers = {};

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => isLoading = true);
    try {
      final result = await userService.fetchUsersForAdmin();

      for (var user in result) {
        final userId = user['id'] as int;
        if (!controllers.containsKey(userId)) {
          controllers[userId] = {
            'username': TextEditingController(text: user['username'] ?? ''),
            'email': TextEditingController(text: user['email'] ?? ''),
            'phone': TextEditingController(text: user['phone'] ?? ''),
            'address': TextEditingController(text: user['address'] ?? ''),
            'balance': TextEditingController(text: user['balance']?.toString() ?? '0'),
            'role': TextEditingController(text: user['role'] ?? 'User'),
          };
        } else {
          // Update existing controllers in case data changed
          controllers[userId]!['username']!.text = user['username'] ?? '';
          controllers[userId]!['email']!.text = user['email'] ?? '';
          controllers[userId]!['phone']!.text = user['phone'] ?? '';
          controllers[userId]!['address']!.text = user['address'] ?? '';
          controllers[userId]!['balance']!.text = user['balance']?.toString() ?? '0';
          controllers[userId]!['role']!.text = user['role'] ?? 'User';
        }
      }

      setState(() {
        users = result;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load users: $e")),
      );
    }
  }

  Future<void> _updateUser(int userId) async {
    final ctrl = controllers[userId]!;
    final updatedData = {
      'username': ctrl['username']!.text,
      'email': ctrl['email']!.text,
      'phone': ctrl['phone']!.text,
      'address': ctrl['address']!.text,
      'balance': double.tryParse(ctrl['balance']!.text) ?? 0,
      'role': ctrl['role']!.text,
    };

    final success = await userService.updateUserInfo(userId, updatedData);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User updated successfully")),
      );
      _loadUsers(); // refresh
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update user")),
      );
    }
  }

  Future<void> _deleteUser(int userId) async {
    final success = await userService.deleteUser(userId);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User deleted")),
      );
      _loadUsers();
    }
  }
  Widget _buildField(String label, TextEditingController? controller) {
  return SizedBox(
    width: 230,
    child: TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (users.isEmpty) return const Center(child: Text("No users found"));

    return ListView.builder(
  padding: const EdgeInsets.all(12),
  itemCount: users.length,
  itemBuilder: (context, index) {
    final user = users[index];
    final id = user['id'] as int;
    final ctrl = controllers[id]!;

    return Card(
      elevation: 4,
      shadowColor: Colors.grey.shade300,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// HEADER
            Row(
  children: [
    CircleAvatar(
      radius: 22,
      backgroundColor: Colors.grey.shade200,
      backgroundImage: user['avatar'] != null && user['avatar'].toString().isNotEmpty
          ? NetworkImage("$baseUrl${user['avatar']}")
          : null,
      child: user['avatar'] == null || user['avatar'].toString().isEmpty
          ? const Icon(Icons.person, color: Colors.grey)
          : null,
    ),
    const SizedBox(width: 10),
    Text(
      "User ID: ${user['id']}",
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),
  ],
),
            const SizedBox(height: 16),

            /// FORM GRID
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [

                _buildField("Username", ctrl['username']),
                _buildField("Email", ctrl['email']),
                _buildField("Phone", ctrl['phone']),
                _buildField("Address", ctrl['address']),
                _buildField("Balance", ctrl['balance']),
                _buildField("Role", ctrl['role']),
              ],
            ),

            const SizedBox(height: 18),

            /// ACTION BUTTONS
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [

                ElevatedButton.icon(
                  onPressed: () => _updateUser(id),
                  icon: const Icon(Icons.save, color: Colors.white),
                  label: const Text("Save", style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    textStyle: const TextStyle(color: Colors.white),
                  ),
                ),

                const SizedBox(width: 10),

                ElevatedButton.icon(
                  onPressed: () => _deleteUser(id),
                  icon: const Icon(Icons.delete, color: Colors.white),
                  label: const Text("Delete", style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    textStyle: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  },
);
  }
}