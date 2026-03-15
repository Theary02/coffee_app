import 'package:flutter/material.dart';
import '../../theme/layout.dart';
import '../../theme/text.dart';
import '../../theme/padding.dart';
import 'mainscreen.dart';
import '../admin/dashboard.dart';
import '../../services/user_service.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final UserService userService = UserService();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _password_hashController = TextEditingController();

  bool isLoading = false;

  Future<void> _login() async {
  setState(() => isLoading = true);

  final username = _usernameController.text.trim();
  final phone = _phoneController.text.trim();
  final passwordHash = _password_hashController.text.trim();

  if (username.isEmpty || phone.isEmpty || passwordHash.isEmpty) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("All fields required")));
    setState(() => isLoading = false);
    return;
  }

  try {
    /// 1️⃣ TRY LOGIN
    final user = await userService.loginUser(username, phone, passwordHash);

    if (user != null) {
      _goToHome(user);
      return;
    }

    /// 2️⃣ ASK CREATE ACCOUNT
    final result = await _showCreateDialog(
        username, phone, passwordHash);

    if (result != null) {
      /// 3️⃣ AUTO LOGIN AFTER CREATE
      final newUser =
          await userService.loginUser(username, phone, passwordHash);

      if (newUser != null) {
        _goToHome(newUser);
      }
    }
  } catch (e) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Error: $e")));
  } finally {
    setState(() => isLoading = false);
  }
}
void _goToHome(Map<String, dynamic> user) {
  if (user['role'] == 'ADMIN') {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AdminDashboard(user: user),
      ),
    );
  } else {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MainScreen(userId: user['id']),
      ),
    );
  }
}
Future<int?> _showCreateDialog(
    String username,
    String phone,
    String passwordHash) {

  final emailController = TextEditingController();
  final addressController = TextEditingController();

  return showDialog<int?>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Create Account"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: emailController,
            decoration: const InputDecoration(labelText: "Email"),
          ),
          TextField(
            controller: addressController,
            decoration: const InputDecoration(labelText: "Address"),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () async {
            final id = await userService.createUser(
              username: username,
              email: emailController.text.trim(),
              password_hash: passwordHash,
              phone: phone,
              address: addressController.text.trim(),
              avatarUrl: "https://example.com/avatar.jpg",
            );

            Navigator.pop(context, id);
          },
          child: const Text("Create"),
        ),
      ],
    ),
  );
}


  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    AppLayout.init(context);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/coffee.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: Color(0xff171433).withAlpha((0.1 * 255).round()),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppPadding.medium),
                child: Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.local_cafe,
                          size: 50, color: Color(0xFF6F4E37)),
                      const SizedBox(height: 15),
                      Text(
                        "Welcome Back",
                        style: AppText.title.copyWith(
                            fontSize: 24, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 25),
                      /// USERNAME
                      TextField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.person),
                          hintText: "Username",
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      /// PHONE
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.phone),
                          hintText: "Phone Number",
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      /// password_hash
                      TextField(
                        controller: _password_hashController,
                        obscureText: true,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.lock),
                          hintText: "password",
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),
                      /// LOGIN BUTTON
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6F4E37),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : const Text(
                                  "Login",
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}