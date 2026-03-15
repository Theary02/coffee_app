import 'package:flutter/material.dart';
import '../../theme/layout.dart';
import '../../theme/text.dart';
import '../../theme/padding.dart';
import '../../services/order_service.dart';
import '../../models/drink.dart';

class OrderDetailScreen extends StatefulWidget {
  final int userId;
  final String receiptNumber;

  const OrderDetailScreen({
    super.key,
    required this.userId,
    required this.receiptNumber,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final OrderService orderService = OrderService();
  bool isLoading = true;
  Map<String, dynamic>? order;

  static const List<OrderStep> steps = [
    OrderStep("Order Confirmed", Icons.inventory_2_outlined, "PENDING"),
    OrderStep("Order Processed", Icons.settings, "PROCESSING"),
    OrderStep("On Delivery", Icons.local_shipping_outlined, "DELIVERY"),
    OrderStep("Order Completed", Icons.thumb_up_alt_outlined, "DONE"),
  ];

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    try {
      setState(() => isLoading = true);

      final result =
          await orderService.fetchOrderByReceipt(widget.receiptNumber);
      print("Raw order result: $result");

      if (result != null) {
        // Ensure status mapping works
        result['status'] = _mapStatus(result['status'] ?? "PENDING");
        setState(() => order = result);
      } else {
        print("No order found for receipt: ${widget.receiptNumber}");
        setState(() => order = null);
      }
    } catch (e) {
      print("Fetch order error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error loading order: $e")),
        );
      }
      setState(() => order = null);
    } finally {
      setState(() => isLoading = false);
    }
  }

  String _mapStatus(String status) {
    switch (status.toUpperCase()) {
      case "COMPLETED":
        return "DONE";
      case "PENDING":
      case "PROCESSING":
      case "DELIVERY":
      case "DONE":
        return status.toUpperCase();
      default:
        return "PENDING";
    }
  }

  int get currentIndex {
    if (order == null) return 0;
    final status = order!['status'] as String? ?? "PENDING";
    final index = steps.indexWhere((s) => s.code == status);
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    AppLayout.init(context);

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (order == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF6F4E37)),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text("Order Details"),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search_off, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                "Order not found",
                style: TextStyle(fontSize: 20, color: Colors.red),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text("Go Back"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppPadding.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildReceipt(),
            const SizedBox(height: 25),
            _buildOrderItems(),
            const SizedBox(height: 25),
            _buildTimeline(),
            const SizedBox(height: 25),
            _buildOrderSummary(),
            const SizedBox(height: 25),
            _buildStatusDisplay(),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF6F4E37)),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        "Order Status Details",
        style: AppText.title.copyWith(color: const Color(0xFF6F4E37)),
      ),
    );
  }

  Widget _buildReceipt() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 5,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.receipt_long, color: Color(0xFF6F4E37)),
              const SizedBox(width: 10),
              Text(
                "Receipt: ${order!['receipt_number'] ?? 'N/A'}",
                style: AppText.body.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Order Type: ${order!['order_type'] ?? 'N/A'}",
                style: AppText.body.copyWith(fontSize: 14),
              ),
              Text(
                "Payment: ${order!['paymentmethod'] ?? 'N/A'}",
                style: AppText.body.copyWith(fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItems() {
    final items = order!['items'] as List<dynamic>? ?? [];

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 5,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Order Items",
            style: AppText.body.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            "${item['drink_name'] ?? 'Unknown'} (${item['size'] ?? 'M'})",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Text(
                          "x${item['quantity'] ?? 1}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6F4E37),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Sweet: ${item['sweetness'] ?? 100}% | Ice: ${item['ice'] ?? 100}%",
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        Text(
                          "\$${double.parse(item['price'].toString()).toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6F4E37),
                          ),
                        ),
                      ],
                    ),
                    if ((item['notes'] as String?)?.isNotEmpty ?? false)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          "Note: ${item['notes']}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.orange,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildOrderSummary() {
    final totalAmount = order!['total_amount'] ?? 0.0;
    final arrivalTime = order!['arrival_time'] ?? 'N/A';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 5,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Arrival Time",
                style: AppText.body.copyWith(fontSize: 14),
              ),
              Text(
                arrivalTime,
                style: AppText.body.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total Amount",
                style: AppText.body.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "\$${double.parse(totalAmount.toString()).toStringAsFixed(2)}",
                style: AppText.body.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF6F4E37),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        return OrderStatusItem(
          icon: step.icon,
          title: step.title,
          isActive: index <= currentIndex,
          isLast: index == steps.length - 1,
        );
      }),
    );
  }

  Widget _buildStatusDisplay() {
    final statusColor = _getStatusColor(order!['status']);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 5,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: statusColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Current Status",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  order!['status'] ?? "PENDING",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "DONE":
        return Colors.green;
      case "DELIVERY":
        return Colors.orange;
      case "PROCESSING":
        return Colors.blue;
      case "PENDING":
      default:
        return Colors.grey;
    }
  }
}

// --- Step model ---
class OrderStep {
  final String title;
  final IconData icon;
  final String code;

  const OrderStep(this.title, this.icon, this.code);
}

// --- Timeline widget ---
class OrderStatusItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isActive;
  final bool isLast;

  const OrderStatusItem({
    super.key,
    required this.icon,
    required this.title,
    required this.isActive,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? const Color(0xFF6F4E37) : Colors.grey[300];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: color,
              child: Icon(icon, size: 16, color: Colors.white),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 60,
                color: isActive ? const Color(0xFF6F4E37) : Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 24),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 6,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
