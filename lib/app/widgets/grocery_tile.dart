import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/models/grocery_item_model.dart';
import '../modules/home/controllers/home_controller.dart';

class GroceryTile extends GetView<HomeController> {
  final GroceryItem item;

  const GroceryTile({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Checkbox(
          activeColor: Colors.green,
          value: item.isBought,
          onChanged: (_) => controller.toggle(item.id),
        ),
        title: Text(
          item.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration:
            item.isBought ? TextDecoration.lineThrough : null,
            color: item.isBought ? Colors.grey : Colors.black,
          ),
        ),
        subtitle: Text(
          'Qty: ${controller.formatQuantity(item.quantity)} ${item.unit} | Category: ${item.category}',
        ),
        trailing: IconButton(
          onPressed: () => controller.delete(item.id),
          icon: const Icon(
            Icons.delete_outline,
            color: Colors.red,
          ),
        ),
      ),
    );
  }
}