import 'package:flutter/material.dart';
import 'package:project_coffee/services/drinks_service.dart';
import 'package:project_coffee/services/order_service.dart';
import 'package:project_coffee/theme/color.dart';
import '../../models/drink.dart';
import 'coffee_order.dart';
import 'order_done.dart';

class OrderHistoryScreen extends StatefulWidget {
  final int userId;
  const OrderHistoryScreen({super.key, required this.userId});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final OrderService orderService = OrderService();
  final DrinkService drinkService = DrinkService();

  bool isLoading = true;
  List<Map<String, dynamic>> orders = [];
  List<Drink> drinks = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final drinkResult = await drinkService.fetchAllDrinks();
      final orderResult = await orderService.fetchOrders(widget.userId);

      setState(() {
        drinks = (drinkResult as List).map((d) => Drink.fromMap(d)).toList();
        orders = List<Map<String, dynamic>>.from(orderResult);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load data: $e")),
      );
    }
  }

  void _handleReorder(Map<String, dynamic> order) {
    if (drinks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No drinks available")),
      );
      return;
    }

    final items = order['items'] as List<dynamic>?;

    if (items == null || items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No items in this order")),
      );
      return;
    }

    final item = items.first;
    final drinkId = int.parse(item['drink_id'].toString());

    final drink = drinks.firstWhere(
      (d) => d.id == drinkId,
      orElse: () => drinks.first,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CoffeeOrderScreen(
          userId: widget.userId,
          drink: drink,
          drinks: drinks,
          previousSize: item['size'] ?? 'M',
          previousQuantity: int.parse(item['quantity'].toString()),
          previousSweetness: int.parse(item['sweetness'].toString()),
          previousIce: int.parse(item['ice'].toString()),
          previousNotes: item['notes'] ?? '',
        ),
      ),
    );
  }

  void _handleReceipt(Map<String, dynamic> order) {
    if (drinks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No drinks available")),
      );
      return;
    }

    final items = order['items'] as List<dynamic>?;

    if (items == null || items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No items in this order")),
      );
      return;
    }

    final item = items.first;
    final drinkId = int.parse(item['drink_id'].toString());

    final drink = drinks.firstWhere(
      (d) => d.id == drinkId,
      orElse: () => drinks.first,
    );

    final drinkOrder = DrinkOrder(
      drink: drink,
      quantity: int.parse(item['quantity'].toString()),
      size: item['size'] ?? 'M',
      sweetness: int.parse(item['sweetness'].toString()),
      ice: int.parse(item['ice'].toString()),
      notes: item['notes'] ?? '',
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OrderDone(
          orders: [drinkOrder],
          totalAmount: order['total_amount'] ?? 0.0,
          paymentMethod: order['paymentmethod'] ?? 'CASH',
          userId: widget.userId,
          receiptNumber: order['receipt_number'] ?? 'N/A',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Order History"),
        backgroundColor: Colors.white,
      ),
      backgroundColor: AppColors.primary.withOpacity(0.1),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
              ? const Center(child: Text("No orders found"))
              : ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        title: Text(
                          "Order - ${order['order_type']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.primary,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Text("Arrival: ${order['arrival_time']}"),
                              ],
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.payment,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Text("Payment: ${order['paymentmethod']}"),
                              ],
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.attach_money,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "Total: \$${double.parse(order['total_amount'].toString()).toStringAsFixed(2)}",
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: FittedBox(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Reorder button
                              OutlinedButton(
                                onPressed: () => _handleReorder(order),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side:
                                      BorderSide(color: AppColors.primary),
                                  minimumSize: const Size(100, 32),
                                ),
                                child: const Text("Reorder"),
                              ),
                              const SizedBox(height: 8),
                              // Receipt button
                              ElevatedButton(
                                onPressed: () => _handleReceipt(order),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  minimumSize: const Size(100, 32),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                ),
                                child: const Text(
                                  "Receipt",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
