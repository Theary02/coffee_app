import 'package:flutter/material.dart';
import '../../services/user_service.dart';
import 'package:qr_flutter/qr_flutter.dart';

class TopUpScreen extends StatefulWidget {
  final int userId;

  const TopUpScreen({super.key, required this.userId});

  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> {
  final UserService userService = UserService();
  double currentBalance = 0.0;
  double selectedAmount = 5.0;
  final List<double> amounts = [5, 10, 20];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  Future<void> _loadBalance() async {
    try {
      final balance = await userService.fetchUserBalance(widget.userId);
      setState(() => currentBalance = balance);
    } catch (e) {
      debugPrint("Error loading balance: $e");
      setState(() => currentBalance = 0.0);
    }
  }

  Future<void> _topUp() async {
    setState(() => isLoading = true);
    try {
      final success = await userService.topUpUserBalance(widget.userId, selectedAmount);
      if (success != null) {
        await _loadBalance();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Top-up successful! +\$${selectedAmount.toInt()} (New Balance: \$${currentBalance.toStringAsFixed(2)})",
            ),
            backgroundColor: Colors.green[600],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to top-up"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Top Up Balance",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.brown,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // QR Code
            QrImageView(
              data: "https://example.com/topup/${widget.userId}?amount=$selectedAmount",
              version: QrVersions.auto,
              size: 220,
            ),
            const SizedBox(height: 20),
            const Text(
              "Scan the QR code to top-up",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 40),

            // Select Amount
            Wrap(
              spacing: 12,
              children: amounts.map((amount) {
                final isSelected = selectedAmount == amount;
                return ChoiceChip(
                  label: Text("\$${amount.toInt()}"),
                  selected: isSelected,
                  onSelected: (_) => setState(() => selectedAmount = amount),
                  selectedColor: Colors.brown,
                  backgroundColor: Colors.grey[300],
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                );
              }).toList(),
            ),
            const SizedBox(height: 40),

            // Pay Button
            ElevatedButton(
              onPressed: isLoading ? null : _topUp,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.brown,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      "Pay / Confirm \$${selectedAmount.toStringAsFixed(0)}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            const SizedBox(height: 30),

            // Current Balance
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "Current Balance: \$${currentBalance.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}