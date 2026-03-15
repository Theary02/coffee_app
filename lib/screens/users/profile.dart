import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/user_service.dart';
import '../../theme/layout.dart';
import '/theme/color.dart';
import 'loginscreeen.dart';

class ProfileScreen extends StatefulWidget {
  final int userId;

  const ProfileScreen({super.key, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService userService = UserService();
  bool isLoading = true;

  String username = '';
  String phone = '';
  String location = '';
  String avatarUrl = '';
  XFile? _pickedImage;
  
  int _refreshCounter = 0;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      setState(() => isLoading = true);
      
      final result = await userService.fetchUserProfile(widget.userId);
      
      print("=== Profile Load ===");
      print("Avatar URL from backend: ${result['avatar_url']}");
      print("Username: ${result['username']}");
      
      setState(() {
        username = result['username'] ?? 'User';
        phone = result['phone'] ?? '';
        location = result['address'] ?? '';
        avatarUrl = result['avatar_url'] ?? '';
        isLoading = false;
        _refreshCounter++;
        print("Avatar URL set in state: $avatarUrl");
      });
    } catch (e) {
      print("Profile load error: $e");
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to load profile: $e")),
        );
      }
    }
  }

  /// ---------- PICK IMAGE ----------
  Future<void> _pickImage() async {
    try {
      if (kIsWeb) {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
          withData: true,
        );

        if (result != null && result.files.isNotEmpty) {
          final file = result.files.first;
          setState(() => _pickedImage = XFile(file.name, bytes: file.bytes));
        }
      } else {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
        );

        if (result != null && result.files.single.path != null) {
          setState(() => _pickedImage = XFile(result.files.single.path!));
        }
      }
    } catch (e) {
      debugPrint("Image pick failed: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to pick image")),
        );
      }
    }
  }

  /// ---------- EDIT PROFILE ----------
  Future<void> _showEditProfile() async {
    final usernameController = TextEditingController(text: username);
    final phoneController = TextEditingController(text: phone);
    final addressController = TextEditingController(text: location);

    final updated = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          "Edit Profile",
          style: TextStyle(
              fontWeight: FontWeight.bold, color: AppColors.primary),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: _getBackgroundImage(),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: _pickImage,
                      child: const CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.brown,
                        child: Icon(Icons.edit,
                            color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField("Username", usernameController),
              _buildTextField("Phone", phoneController),
              _buildTextField("Address", addressController),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text("Cancel", style: TextStyle(color: Colors.brown)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, {
              'username': usernameController.text.trim(),
              'phone': phoneController.text.trim(),
              'address': addressController.text.trim(),
            }),
            child:
                const Text("Save", style: TextStyle(color: Colors.brown)),
          ),
        ],
      ),
    );

    if (updated != null) {
      // Show loading dialog
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          },
        );
      }

      try {
        String avatarToSave = avatarUrl;

        // Upload image if selected
        if (_pickedImage != null) {
          print("=== Starting Avatar Upload ===");
          final uploadedUrl =
              await userService.uploadProfileImage(widget.userId, _pickedImage!);

          if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
            print("Upload successful: $uploadedUrl");
            avatarToSave = uploadedUrl;
          } else {
            print("Upload returned null or empty");
            if (mounted) Navigator.pop(context); // Close loading
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Failed to upload image")),
              );
            }
            return;
          }
        }

        // Update profile
        print("=== Updating Profile ===");
        print("Username: ${updated['username']}");
        print("Phone: ${updated['phone']}");
        print("Address: ${updated['address']}");
        print("Avatar: $avatarToSave");

        final success = await userService.updateUserProfile(widget.userId, {
          'username': updated['username']!,
          'phone': updated['phone']!,
          'address': updated['address']!,
          'avatar_url': avatarToSave,
        });

        // Close loading dialog
        if (mounted) {
          Navigator.pop(context);
        }

        if (success) {
          print("Profile update successful");
          
          // Clear Flutter image cache
          imageCache.clearCache();
          
          // Clear network image cache
          imageCache.clear();
          imageCache.clearLiveImages();
          
          // Reset picked image
          setState(() => _pickedImage = null);
          
          // Small delay to ensure cache is cleared
          await Future.delayed(const Duration(milliseconds: 500));
          
          // Reload profile with fresh data
          await _loadUserProfile();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("✓ Profile updated successfully!"),
                duration: Duration(seconds: 2),
              ),
            );
          }
        } else {
          print("Profile update failed");
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("✗ Failed to update profile.")),
            );
          }
        }
      } catch (e) {
        print("Error during profile update: $e");
        if (mounted) {
          Navigator.pop(context); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: $e")),
          );
        }
      }
    }
  }

  /// Helper to get image provider with unique key
  ImageProvider? _getBackgroundImage() {
    if (_pickedImage != null) {
      if (kIsWeb) {
        return NetworkImage(_pickedImage!.path);
      } else {
        return FileImage(File(_pickedImage!.path));
      }
    }

    if (avatarUrl.isNotEmpty) {
      print("Loading avatar from: $avatarUrl");
      return NetworkImage(avatarUrl);
    }

    return null;
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: AppColors.primary),
          filled: true,
          fillColor: Colors.grey.shade100,
          border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
      ),
    );
  }

  Widget _buildTile(IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: Text(value.isEmpty ? "Not set" : value),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppLayout.init(context);

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Stack(
          children: [
            // Top Background
            Container(
              height: 220,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),

            // Profile Content
            SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  // Avatar with rebuild key
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      key: ValueKey('avatar_$_refreshCounter'),
                      radius: 55,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        key: ValueKey('inner_avatar_$_refreshCounter'),
                        radius: 50,
                        backgroundImage: _getBackgroundImage(),
                        backgroundColor: Colors.grey[300],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    username,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Floating Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Card(
                      elevation: 8,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            _buildTile(Icons.person, "Username", username),
                            const Divider(),
                            _buildTile(Icons.phone, "Phone", phone),
                            const Divider(),
                            _buildTile(
                                Icons.location_on, "Address", location),
                            const SizedBox(height: 20),

                            // Edit Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _showEditProfile,
                                icon: const Icon(Icons.edit,
                                    color: Colors.white),
                                label: const Text(
                                  "Edit Profile",
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Logout Button
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const LoginScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.logout,
                                    color: AppColors.primary),
                                label: const Text(
                                  "Logout",
                                  style:
                                      TextStyle(color: AppColors.primary),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side:
                                      BorderSide(color: AppColors.primary),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on ImageCache {
  void clearCache() {}
}
