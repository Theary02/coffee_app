import 'package:flutter/material.dart';
import '../../services/order_service.dart';

class AdminOrderManagement extends StatefulWidget {
  const AdminOrderManagement({super.key});

  @override
  State<AdminOrderManagement> createState() => _AdminOrderManagementState();
}

class _AdminOrderManagementState extends State<AdminOrderManagement> {
  final OrderService orderService = OrderService();
  final String baseUrl = OrderService().baseUrl;
  bool isLoading = true;
  List<Map<String, dynamic>> orders = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => isLoading = true);
    try {
      final result = await orderService.fetchOrdersForAdmin();
      setState(() {
        orders = result;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load orders: $e")),
      );
    }
  }

  Future<void> _deleteOrder(int orderId) async {
    setState(() => isLoading = true);
    final success = await orderService.deleteOrder(orderId);
    setState(() => isLoading = false);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(content: Text(success ? "Order deleted" : "Failed to delete order")),
    );
    _loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (orders.isEmpty) return const Center(child: Text("No orders found"));

    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(Colors.grey.shade200),
            columnSpacing: 28,
            dataRowMinHeight: 70,
            dataRowMaxHeight: 120,
            columns: const [
              DataColumn(label: Text("Order ID")),
              DataColumn(label: Text("User ID")),
              DataColumn(label: Text("Type")),
              DataColumn(label: Text("Arrival")),
              DataColumn(label: Text("Total")),
              DataColumn(label: Text("Payment")),
              DataColumn(label: Text("Status")),
              DataColumn(label: Text("Items")),
              DataColumn(label: Text("Action")),
            ],
            rows: orders.map((order) {
              final itemsList = order['items'] as List? ?? [];
              final itemsText = itemsList
                  .map((item) => "• ${item['drink_name'] ?? 'Unknown'} (${item['size'] ?? 'M'}) x${item['quantity'] ?? 1}")
                  .join("\n");
              final status = (order['status'] ?? "PENDING").toString();

              return DataRow(cells: [
                DataCell(Text("#${order['order_id']}")),
                DataCell(Text(order['user_id'].toString())),
                DataCell(Text(order['order_type'] ?? '-')),
                DataCell(Text(order['arrival_time'] ?? '-')),
                DataCell(Text("\$${order['total_amount']}", style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(order['paymentmethod'] ?? '-')),
                DataCell(Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: status == "COMPLETED" ? Colors.green.shade100 : Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: status == "COMPLETED" ? Colors.green : Colors.orange,
                    ),
                  ),
                )),
                DataCell(SizedBox(
                  width: 220,
                  child: Text(
                    itemsText,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(height: 1.4),
                  ),
                )),
                DataCell(Row(
                  children: [
                    DropdownButton<String>(
                      value: order['status'] ?? 'PENDING',
                      items: ['PENDING', 'PROCESSING', 'COMPLETED', 'DONE']
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: s == "COMPLETED"
                                            ? Colors.green
                                            : s == "PROCESSING"
                                                ? Colors.orange
                                                : Colors.grey)),
                              ))
                          .toList(),
                      onChanged: (newStatus) async {
                        if (newStatus == null) return;
                        setState(() => isLoading = true);
                        final success = await orderService.updateOrderStatus(order['order_id'], newStatus);
                        setState(() => isLoading = false);
                        if (success) _loadOrders();
                      },
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _deleteOrder(order['order_id']),
                      icon: const Icon(Icons.delete, size: 16, color: Colors.white),
                      label: const Text("Delete", style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ],
                )),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }
}