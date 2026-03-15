import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../services/drinks_service.dart';
import 'package:project_coffee/theme/color.dart';

class AdminProductManagement extends StatefulWidget {
  const AdminProductManagement({super.key});

  @override
  State<AdminProductManagement> createState() => _AdminProductManagementState();
}

class _AdminProductManagementState extends State<AdminProductManagement> {
  final DrinkService drinkService = DrinkService();
  final ImagePicker picker = ImagePicker();
  final String baseUrl = DrinkService().baseUrl;
  bool isLoadingCategories = true;
  bool isLoadingDrinks = true;

  List<Map<String, dynamic>> categories = [];
  List<Map<String, dynamic>> drinks = [];

  // Controllers
  Map<int, TextEditingController> categoryControllers = {};
  Map<int, Map<String, TextEditingController>> drinkControllers = {};
  Map<int, int?> drinkCategorySelection = {};
  Map<int, String?> drinkImages = {};
  Map<int, XFile?> pickedImages = {}; // local picked file
  Map<int, Uint8List?> pickedImageBytes = {}; // bytes for web preview

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadDrinks();
  }

  @override
  void dispose() {
    for (var c in categoryControllers.values) {
      c.dispose();
    }
    for (var map in drinkControllers.values) {
      for (var c in map.values) {
        c.dispose();
      }
    }
    super.dispose();
  }

  // ===== Load Categories =====
  Future<void> _loadCategories() async {
    setState(() => isLoadingCategories = true);
    try {
      final result = await drinkService.fetchCategories();
      categoryControllers = {
        for (var cat in result)
          cat['id'] as int: TextEditingController(text: cat['name'] ?? ''),
      };
      setState(() {
        categories = result;
        isLoadingCategories = false;
      });
    } catch (e) {
      setState(() => isLoadingCategories = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to load categories: $e")));
    }
  }

  // ===== Load Drinks =====
  Future<void> _loadDrinks() async {
    setState(() => isLoadingDrinks = true);
    try {
      final result = await drinkService.fetchDrinksWithCategories();
      drinkControllers = {
        for (var d in result)
          d['id'] as int: {
            'name': TextEditingController(text: d['name'] ?? ''),
            'description': TextEditingController(text: d['description'] ?? ''),
            'price_s': TextEditingController(
              text: d['price_s']?.toString() ?? '0',
            ),
            'price_m': TextEditingController(
              text: d['price_m']?.toString() ?? '0',
            ),
            'price_l': TextEditingController(
              text: d['price_l']?.toString() ?? '0',
            ),
            'rating': TextEditingController(
              text: d['rating']?.toString() ?? '0',
            ),
          },
      };
      drinkCategorySelection = {
        for (var d in result) d['id'] as int: d['category_id'],
      };
      setState(() {
        drinks = result;
        isLoadingDrinks = false;
      });
    } catch (e) {
      setState(() => isLoadingDrinks = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to load drinks: $e")));
    }
  }

  Widget drinkImage(String? image) {
    if (image == null || image.isEmpty) {
      return Container(
        width: 60,
        height: 60,
        color: Colors.grey.shade200,
        child: const Icon(Icons.local_cafe),
      );
    }

    return Image.network(
      "$baseUrl$image",
      width: 60,
      height: 60,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: Colors.grey.shade200,
        child: const Icon(Icons.broken_image),
      ),
    );
  }

  // ===== Upload Image =====
  Future<String?> uploadImage({
    String? filePath,
    Uint8List? webBytes,
    String? fileName,
  }) async {
    final request = http.MultipartRequest("POST", Uri.parse("$baseUrl/upload"));
    if (filePath != null) {
      request.files.add(await http.MultipartFile.fromPath("image", filePath));
    } else if (webBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          "image",
          webBytes,
          filename: fileName ?? "upload.jpg",
        ),
      );
    } else {
      return null;
    }
    final response = await request.send();
    if (response.statusCode == 200) {
      final res = await response.stream.bytesToString();
      return jsonDecode(res)["image"];
    }
    return null;
  }

  // ===== Pick Image =====
  Future<void> pickImage(int drinkId) async {
    final XFile? picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    Uint8List bytes = await picked.readAsBytes();

    setState(() {
      pickedImages[drinkId] = picked;
      pickedImageBytes[drinkId] = bytes;
    });
  }

  // ===== Drink Actions =====
  Future<void> _updateDrink(int drinkId) async {
    final ctrl = drinkControllers[drinkId]!;

    final request = http.MultipartRequest(
      "PUT",
      Uri.parse("$baseUrl/drinks/$drinkId"),
    );

    /// TEXT DATA
    request.fields['name'] = ctrl['name']!.text;
    request.fields['description'] = ctrl['description']!.text;
    request.fields['price_s'] = ctrl['price_s']!.text;
    request.fields['price_m'] = ctrl['price_m']!.text;
    request.fields['price_l'] = ctrl['price_l']!.text;
    request.fields['rating'] = ctrl['rating']!.text;
    request.fields['category_id'] = drinkCategorySelection[drinkId].toString();

    /// keep old image if no new image
    final oldImage = drinks.firstWhere((d) => d['id'] == drinkId)['image'];

    request.fields['image'] = oldImage ?? "";

    /// ✅ upload NEW image only if picked
    if (pickedImages[drinkId] != null) {
      if (kIsWeb) {
        request.files.add(
          http.MultipartFile.fromBytes(
            "file", // MUST MATCH MULTER
            pickedImageBytes[drinkId]!,
            filename: pickedImages[drinkId]!.name,
          ),
        );
      } else {
        request.files.add(
          await http.MultipartFile.fromPath(
            "file", // MUST MATCH MULTER
            pickedImages[drinkId]!.path,
          ),
        );
      }
    }

    final response = await request.send();

    final body = await response.stream.bytesToString();
    print(body);

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Drink updated successfully")),
      );

      pickedImages.remove(drinkId);
      pickedImageBytes.remove(drinkId);

      _loadDrinks();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Update failed: $body")));
    }
  }

  // ===== Delete Drink =====
  Future<void> _deleteDrink(int drinkId) async {
    final success = await drinkService.deleteDrink(drinkId);
    if (success) _loadDrinks();
  }

  // ===== Build Drinks Table =====
  Widget buildDrinksTable() {
    return _tableWrapper(
      DataTable(
        headingRowColor: WidgetStateProperty.all(Colors.grey.shade200),
        columnSpacing: 28,
        columns: const [
          DataColumn(label: Text("Name")),
          DataColumn(label: Text("Image")),
          DataColumn(label: Text("Description")),
          DataColumn(label: Text("Price S")),
          DataColumn(label: Text("Price M")),
          DataColumn(label: Text("Price L")),
          DataColumn(label: Text("Category")),
          DataColumn(label: Text("Rating")),
          DataColumn(label: Text("Action")),
        ],
        rows: drinks.map((drink) {
          final id = drink['id'] as int;
          final ctrl = drinkControllers[id]!;

          return DataRow(
            cells: [
              // Name
              DataCell(
                SizedBox(
                  width: 140,
                  child: TextField(controller: ctrl['name']),
                ),
              ),

              // Image
              DataCell(
                InkWell(
                  onTap: () => pickImage(id),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: pickedImages[id] != null
                        ? (kIsWeb
                              ? Image.memory(
                                  pickedImageBytes[id]!,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                )
                              : Image.file(
                                  File(pickedImages[id]!.path),
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                ))
                        : (drink['image'] != null && drink['image'].isNotEmpty)
                        ? Image.network(
                            "$baseUrl${drink['image']}",
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.broken_image),
                          )
                        : Container(
                            width: 60,
                            height: 60,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.add_a_photo),
                          ),
                  ),
                ),
              ),

              // Description
              DataCell(
                SizedBox(
                  width: 180,
                  child: TextField(controller: ctrl['description']),
                ),
              ),

              // Prices
              DataCell(
                SizedBox(
                  width: 80,
                  child: TextField(controller: ctrl['price_s']),
                ),
              ),
              DataCell(
                SizedBox(
                  width: 80,
                  child: TextField(controller: ctrl['price_m']),
                ),
              ),
              DataCell(
                SizedBox(
                  width: 80,
                  child: TextField(controller: ctrl['price_l']),
                ),
              ),

              // Category dropdown
              DataCell(
                DropdownButton<int>(
                  value: drinkCategorySelection[id],
                  items: categories
                      .map(
                        (cat) => DropdownMenuItem<int>(
                          value: cat['id'],
                          child: Text(cat['name']),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      drinkCategorySelection[id] = value;
                    });
                  },
                ),
              ),

              // Rating
              DataCell(
                SizedBox(
                  width: 60,
                  child: TextField(controller: ctrl['rating']),
                ),
              ),

              // Actions
              DataCell(
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _updateDrink(id),
                      icon: const Icon(
                        Icons.save,
                        size: 16,
                        color: Colors.white,
                      ),
                      label: const Text(
                        "Save",
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _deleteDrink(id),
                      icon: const Icon(
                        Icons.delete,
                        size: 16,
                        color: Colors.white,
                      ),
                      label: const Text(
                        "Delete",
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ===== Table Wrapper =====
  Widget _tableWrapper(Widget table) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: table,
        ),
      ),
    );
  }

  // ===== Build UI =====
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          /// Categories section (same as your code)
          _adminSection(
            title: "Categories",
            onAdd: _addCategory,
            child: isLoadingCategories
                ? const Center(child: CircularProgressIndicator())
                : _tableWrapper(
                    DataTable(
                      headingRowColor: WidgetStateProperty.all(
                        Colors.grey.shade200,
                      ),
                      columnSpacing: 40,
                      columns: const [
                        DataColumn(label: Text("ID")),
                        DataColumn(label: Text("Name")),
                        DataColumn(label: Text("Action")),
                      ],
                      rows: categories.map((cat) {
                        final id = cat['id'] as int;
                        return DataRow(
                          cells: [
                            DataCell(Text("$id")),
                            DataCell(
                              SizedBox(
                                width: 180,
                                child: TextField(
                                  controller: categoryControllers[id],
                                ),
                              ),
                            ),
                            DataCell(
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () => _updateCategory(id),
                                    icon: const Icon(
                                      Icons.save,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                    label: const Text(
                                      "Save",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    onPressed: () => _deleteCategory(id),
                                    icon: const Icon(
                                      Icons.delete,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                    label: const Text(
                                      "Delete",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),

          const SizedBox(height: 24),

          /// Drinks section
          _adminSection(
            title: "Drinks",
            onAdd: _addDrink,
            child: isLoadingDrinks
                ? const Center(child: CircularProgressIndicator())
                : buildDrinksTable(),
          ),
        ],
      ),
    );
  }

  Widget _adminSection({
    required String title,
    required VoidCallback onAdd,
    required Widget child,
  }) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text(
                    "Add",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }

  // ===== Category Actions =====
  Future<void> _addCategory() async {
    final success = await drinkService.addCategory("New Category");
    if (success) _loadCategories();
  }

  Future<void> _updateCategory(int id) async {
    final name = categoryControllers[id]!.text;
    final success = await drinkService.updateCategory(id, name);
    if (success) _loadCategories();
  }

  Future<void> _deleteCategory(int id) async {
    final success = await drinkService.deleteCategory(id);
    if (success) _loadCategories();
  }

  // ===== Add Drink =====
  Future<void> _addDrink() async {
    final nameCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Drink"),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: "Drink name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await drinkService.addDrink({
                'name': nameCtrl.text,
                'description': '',
                'price_s': 0,
                'price_m': 0,
                'price_l': 0,
                'rating': 0,
                'category_id': categories.isNotEmpty
                    ? categories.first['id']
                    : null,
              });
              Navigator.pop(context);
              if (success) _loadDrinks();
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }
}
