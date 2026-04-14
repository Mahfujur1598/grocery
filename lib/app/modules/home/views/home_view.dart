import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/grocery_tile.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Grocery List"),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: controller.openSheet,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Obx(() {
            final total = controller.items.length;
            final boughtCount =
                controller.items.where((e) => e.isBought).length;
            final unboughtCount =
                controller.items.where((e) => !e.isBought).length;

            return Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.green.shade400,
                    Colors.green.shade700,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "My Grocery",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Total: $total",
                    style: const TextStyle(color: Colors.white),
                  ),
                  Text(
                    "Bought: $boughtCount",
                    style: const TextStyle(color: Colors.white),
                  ),
                  Text(
                    "Unbought: $unboughtCount",
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            );
          }),
          Obx(() {
            final selected = controller.selectedCategory.value;
            final categories = controller.categories;

            return SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (_, i) {
                  final cat = categories[i];
                  final isSelected = selected == cat;

                  return Padding(
                    padding: const EdgeInsets.all(4),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      selectedColor: Colors.green,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onSelected: (_) => controller.setFilter(cat),
                    ),
                  );
                },
              ),
            );
          }),
          Expanded(
            child: Obx(() {
              final selected = controller.selectedCategory.value;
              final currentItems = controller.items.toList();

              final list = selected == 'All'
                  ? currentItems
                  : currentItems
                  .where((e) => e.category == selected)
                  .toList();

              if (list.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 80,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "No items yet",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) => GroceryTile(item: list[i]),
              );
            }),
          ),
        ],
      ),
    );
  }
}