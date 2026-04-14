import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/grocery_item_model.dart';
import '../../../data/services/storage_service.dart';

class HomeController extends GetxController {
  final items = <GroceryItem>[].obs;

  final selectedCategory = 'All'.obs;
  final selectedCategoryForForm = 'Vegetables'.obs;
  final selectedUnit = 'kg'.obs;

  final nameController = TextEditingController();
  final quantityController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  final categories = [
    'All',
    'Vegetables',
    'Fruits',
    'Dairy',
    'Meat',
    'Snacks',
    'Beverages',
    'Others',
  ];

  final units = ['gm', 'kg', 'ml', 'liter', 'pcs', 'dozen', 'pack'];

  @override
  void onInit() {
    super.onInit();
    loadItems();
  }

  @override
  void onClose() {
    nameController.dispose();
    quantityController.dispose();
    super.onClose();
  }

  void loadItems() {
    final data = StorageService.read();

    items.assignAll(
      data
          .map((e) => GroceryItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Future<void> saveItems() async {
    final data = items.map((e) => e.toJson()).toList();
    await StorageService.write(data);
  }

  Future<void> addItem() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    final item = GroceryItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: nameController.text.trim(),
      quantity: double.parse(quantityController.text.trim()),
      unit: selectedUnit.value,
      category: selectedCategoryForForm.value,
      isBought: false,
    );

    items.add(item);
    await saveItems();

    clearForm();
    Get.back();

  }

  Future<void> toggle(String id) async {
    final index = items.indexWhere((e) => e.id == id);
    if (index == -1) return;

    items[index] = items[index].copyWith(isBought: !items[index].isBought);

    items.refresh();
    await saveItems();
  }

  Future<void> delete(String id) async {
    items.removeWhere((e) => e.id == id);
    await saveItems();

  }

  void setFilter(String cat) {
    selectedCategory.value = cat;
  }

  void clearForm() {
    nameController.clear();
    quantityController.clear();
    selectedCategoryForForm.value = 'Vegetables';
  }

  String formatQuantity(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  InputDecoration appInputDecoration({
    required String hintText,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(icon, color: Colors.green),
      filled: true,
      fillColor: Color(0xFFF4F7F5),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Colors.green, width: 1.2),
      ),
    );
  }

  void openSheet() {
    clearForm();

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 14,
          bottom: MediaQuery.of(Get.context!).viewInsets.bottom + 20,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFFFDFDFD),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SafeArea(
          top: false,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 55,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Add Grocery Item",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E1E1E),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Add your shopping item with quantity and category",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  TextFormField(
                    controller: nameController,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: "Enter item name",
                      prefixIcon: const Icon(
                        Icons.shopping_bag_outlined,
                        color: Colors.green,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF4F7F5),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: Colors.green,
                          width: 1.2,
                        ),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return "Enter item name";
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: quantityController,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            hintText: "Enter quantity",
                            prefixIcon: const Icon(
                              Icons.format_list_numbered,
                              color: Colors.green,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF4F7F5),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 18,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: const BorderSide(
                                color: Colors.green,
                                width: 1.2,
                              ),
                            ),
                          ),
                          validator: (v) {
                            final value = double.tryParse(v ?? '');
                            if (value == null || value <= 0) {
                              return "Enter valid quantity";
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(width: 12),
                      SizedBox(
                        width: 130,
                        child: Obx(() {
                          final currentValue = selectedUnit.value;
                          return DropdownButtonFormField<String>(
                            value: currentValue,
                            decoration: InputDecoration(
                              hintText: "Unit",

                              filled: true,
                              fillColor: Color(0xFFF4F7F5),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 18,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(
                                  color: Colors.green,
                                  width: 1.2,
                                ),
                              ),
                            ),
                              items: units
                                  .map(
                                    (e) => DropdownMenuItem<String>(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  selectedUnit.value = v;
                                }
                              },
                          );
                        }),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),
                  Obx(() {
                    final currentValue = selectedCategoryForForm.value;

                    return DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: currentValue,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded),
                      decoration: InputDecoration(
                        hintText: "Select category",
                        prefixIcon: const Icon(
                          Icons.category_outlined,
                          color: Colors.green,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF4F7F5),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 18,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Colors.green,
                            width: 1.2,
                          ),
                        ),
                      ),
                      items: categories
                          .where((e) => e != 'All')
                          .map(
                            (e) => DropdownMenuItem<String>(
                              value: e,
                              child: Text(e),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          selectedCategoryForForm.value = v;
                        }
                      },
                    );
                  }),

                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: addItem,
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text(
                        "Add Item",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}
