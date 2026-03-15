import 'package:flutter/material.dart';
import '../../models/drink.dart';
import '../../theme/color.dart';
import '../../theme/padding.dart';
import '../../theme/text.dart';
import 'mainscreen.dart';
import 'order_detail.dart';


class OrderDone extends StatelessWidget {
  final double totalAmount;
  final String paymentMethod;
  final int userId;
  final String receiptNumber;
  final List<DrinkOrder> orders;

  const OrderDone({
    super.key,
    required this.orders,
    required this.totalAmount,
    required this.paymentMethod,
    required this.userId,
    required this.receiptNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppPadding.large),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Icon(Icons.receipt_long, size: 80, color: AppColors.primary),
              const SizedBox(height: 16),
              Text('Thank You for Your Order!', style: AppText.title.copyWith(color: Colors.black87)),
              const SizedBox(height: 4),
              Text('Receipt #$receiptNumber', style: AppText.body.copyWith(color: Colors.black54)),
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                  child: ListView.separated(
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${order.drink.name} x${order.quantity} ${order.size} ICE${order.ice} SUGAR${order.sweetness} NOTE:${order.notes}',
                              style: AppText.body.copyWith(fontWeight: FontWeight.w500),
                            ),
                          ),
                          Text('\$${order.totalPrice.toStringAsFixed(2)}', style: AppText.body.copyWith(fontWeight: FontWeight.bold)),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total', style: AppText.subtitle.copyWith(fontWeight: FontWeight.bold)),
                  Text('\$${totalAmount.toStringAsFixed(2)}', style: AppText.subtitle.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 16),
              Text('Payment Method: $paymentMethod', style: AppText.body.copyWith(color: Colors.black54)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MainScreen(userId: userId))),
                  child: Text('Back to Home', style: AppText.button.copyWith(color: AppColors.primary)),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 54,
                
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.brown, // set background to brown
                  ),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailScreen(userId: userId, receiptNumber: receiptNumber))),
                  child: Text('Track Your Order', style: AppText.button.copyWith(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}