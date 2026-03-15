import 'package:flutter/material.dart';
import 'package:project_coffee/screens/users/coffee_order.dart';
import '../../models/drink.dart';
import '../../theme/color.dart';
import '../../theme/padding.dart';
import '../../theme/text.dart';
import '../../services/order_service.dart';
import 'order_done.dart';
import '../../services/user_service.dart';

class OrderPayment extends StatefulWidget {
  final List<DrinkOrder> orders;
  final OrderType orderType;
  final ArrivalTime arrivalTime;
  final int userId;

  const OrderPayment({
    super.key,
    required this.userId,
    required this.orders,
    required this.orderType,
    required this.arrivalTime,
  });

  @override
  State<OrderPayment> createState() => _OrderPaymentState();
}

class _OrderPaymentState extends State<OrderPayment> {
  final OrderService orderService = OrderService();
  final UserService userService = UserService();
  bool isLoading = false;

  String selectedMethod = "CASH";

  final List<Map<String, dynamic>> paymentMethods = [
    {"name": "CASH", "icon": Icons.money},
    {"name": "TOP_UP", "icon": Icons.account_balance_wallet},
    {"name": "CARD", "icon": Icons.credit_card},
  ];

  double get totalAmount =>
      widget.orders.fold(0, (sum, order) => sum + order.totalPrice);

  Future<void> _payAndSaveOrder() async {
    setState(() => isLoading = true);

    final receiptNumber =
        'RCPT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    try {
      // Check TOP_UP balance
      if (selectedMethod == "TOP_UP") {
        final success =
            await userService.deductUserBalance(widget.userId, totalAmount);

        if (!success) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Insufficient TOP-UP balance")),
          );
          setState(() => isLoading = false);
          return;
        }
      }

      // Save order
      final orderId = await orderService.saveOrderToDb(
        userId: widget.userId,
        orderType: widget.orderType.name,
        arrivalTime: widget.arrivalTime.name,
        totalAmount: totalAmount,
        paymentmethod: selectedMethod,
        items: widget.orders,
        receiptNumber: receiptNumber,
      );

      if (orderId == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to save order")),
        );
        setState(() => isLoading = false);
        return;
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderDone(
            orders: widget.orders,
            totalAmount: totalAmount,
            paymentMethod: selectedMethod,
            userId: widget.userId,
            receiptNumber: receiptNumber,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Payment failed: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.text),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppPadding.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('YOUR ORDER', style: AppText.title),
            const SizedBox(height: AppPadding.large),
            Expanded(
              child: ListView(
                children: widget.orders
                    .map((order) => _itemRow(
                          order.drink.name,
                          "\$${order.totalPrice.toStringAsFixed(2)}",
                          order.quantity,
                          order.drink.image,
                        ))
                    .toList(),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Payment Method", style: AppText.subtitle),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedMethod,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: paymentMethods.map((method) {
                    return DropdownMenuItem<String>(
                      value: method['name'] as String,
                      child: Row(
                        children: [
                          Icon(method['icon'] as IconData, size: 20),
                          const SizedBox(width: 10),
                          Text(method['name'] as String),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => selectedMethod = value);
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total", style: AppText.subtitle),
                    Text(
                      "\$${totalAmount.toStringAsFixed(2)}",
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildBlackButton("PAY NOW", _payAndSaveOrder),
                const SizedBox(height: 25),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemRow(String title, String price, int qty, String img) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          img,
          width: 80,
          height: 80,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Container(width: 80, height: 80, color: Colors.grey),
        ),
      ),
      title: Text(title, style: AppText.subtitle),
      subtitle: Text(price, style: AppText.body),
      trailing: Text("x$qty", style: AppText.subtitle),
    );
  }

  Widget _buildBlackButton(String label, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.black,
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppText.button),
          const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
        ],
      ),
    );
  }
}