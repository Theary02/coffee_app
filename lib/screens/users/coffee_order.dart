import 'package:flutter/material.dart';
import '../../models/drink.dart';
import 'order_payment.dart';
import 'mainscreen.dart';

enum OrderType { pickup, tableIn }
enum ArrivalTime { arrived, fiveMin }

class CoffeeOrderScreen extends StatefulWidget {
  final int userId;
  final Drink drink;
  final List<Drink> drinks;

  final String? previousSize;
  final int? previousQuantity;
  final int? previousSweetness;
  final int? previousIce;
  final String? previousNotes;

  const CoffeeOrderScreen({
    super.key,
    required this.userId,
    required this.drink,
    required this.drinks,
    this.previousSize,
    this.previousQuantity,
    this.previousSweetness,
    this.previousIce,
    this.previousNotes,
  });

  @override
  State<CoffeeOrderScreen> createState() => _CoffeeOrderScreenState();
}

class _CoffeeOrderScreenState extends State<CoffeeOrderScreen> {
  late int currentIndex;
  late List<Drink> drinks;

  late String selectedSize;
  late int quantity;
  late int sweetness;
  late int ice;
  late TextEditingController notesController;

  final List<DrinkOrder> cart = [];

  OrderType orderType = OrderType.pickup;
  ArrivalTime arrivalTime = ArrivalTime.arrived;

  bool slideFromRight = true;

  double get cartTotal => cart.fold(0, (sum, item) => sum + item.totalPrice);

  @override
  void initState() {
    super.initState();

    drinks = widget.drinks;

    // Find the index of the drink being ordered
    currentIndex = drinks.indexWhere((d) => d.id == widget.drink.id);
    if (currentIndex == -1) currentIndex = 0;

    // Prefill previous order values if coming from reorder
    selectedSize = widget.previousSize ?? 'M';
    quantity = widget.previousQuantity ?? 1;
    sweetness = widget.previousSweetness ?? 100;
    ice = widget.previousIce ?? 100;
    notesController = TextEditingController(text: widget.previousNotes ?? '');
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drink = drinks[currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF846046),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // IMAGE SLIDER
              if (drinks.length > 1)
                SizedBox(
                  height: 290,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder: (child, animation) {
                          final offsetAnimation = Tween<Offset>(
                            begin: slideFromRight
                                ? const Offset(1, 0)
                                : const Offset(-1, 0),
                            end: Offset.zero,
                          ).animate(animation);

                          return SlideTransition(
                            position: offsetAnimation,
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        child: Image.network(
                          drink.image,
                          key: ValueKey(drink.id),
                          width: double.infinity,
                          height: 230,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: double.infinity,
                              height: 230,
                              color: Colors.grey[300],
                              child: const Icon(Icons.image_not_supported),
                            );
                          },
                        ),
                      ),
                      // Close button
                      Positioned(
                        top: 10,
                        left: 10,
                        child: IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 28,
                          ),
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    MainScreen(userId: widget.userId),
                              ),
                            );
                          },
                        ),
                      ),
                      // Slider navigation
                      if (drinks.length > 1) ...[
                        Positioned(
                          left: 10,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_ios),
                            color: Colors.white,
                            onPressed: currentIndex > 0
                                ? () {
                                    setState(() {
                                      slideFromRight = false;
                                      currentIndex--;
                                      // Reset quantity when switching drinks
                                      quantity = 1;
                                    });
                                  }
                                : null,
                          ),
                        ),
                        Positioned(
                          right: 10,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_forward_ios),
                            color: Colors.white,
                            onPressed: currentIndex < drinks.length - 1
                                ? () {
                                    setState(() {
                                      slideFromRight = true;
                                      currentIndex++;
                                      // Reset quantity when switching drinks
                                      quantity = 1;
                                    });
                                  }
                                : null,
                          ),
                        ),
                      ]
                    ],
                  ),
                )
              else
                // Single drink image
                Image.network(
                  drink.image,
                  width: double.infinity,
                  height: 230,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: double.infinity,
                      height: 230,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported),
                    );
                  },
                ),

              const SizedBox(height: 20),

              // ORDER CARD
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Text(
                      drink.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      drink.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 20),

                    // SIZE SELECTION
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: drink.prices.keys.map((size) {
                        final isSelected = size == selectedSize;
                        return GestureDetector(
                          onTap: () => setState(() => selectedSize = size),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF846046)
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              size,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),

                    // QUANTITY SELECTION
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Quantity:'),
                        const SizedBox(width: 10),
                        IconButton(
                          icon: const Icon(Icons.remove_circle),
                          color: const Color(0xFF846046),
                          onPressed: quantity > 1
                              ? () => setState(() => quantity--)
                              : null,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            quantity.toString(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle),
                          color: const Color(0xFF846046),
                          onPressed: () => setState(() => quantity++),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // SWEETNESS
                    const Text('Sweetness'),
                    Slider(
                      value: sweetness.toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 4,
                      label: '$sweetness%',
                      activeColor: const Color(0xFF846046),
                      onChanged: (value) =>
                          setState(() => sweetness = value.toInt()),
                    ),

                    // ICE
                    const Text('Ice'),
                    Slider(
                      value: ice.toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 4,
                      label: '$ice%',
                      activeColor: const Color(0xFF846046),
                      onChanged: (value) => setState(() => ice = value.toInt()),
                    ),

                    // NOTES
                    TextField(
                      controller: notesController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Notes (e.g. less sugar, oat milk)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ADD TO CART BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF846046),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          final newOrder = DrinkOrder(
                            drink: drink,
                            size: selectedSize,
                            quantity: quantity,
                            sweetness: sweetness,
                            ice: ice,
                            notes: notesController.text,
                          );

                          final index = cart.indexWhere(
                              (item) => item.isSameAs(newOrder));
                          
                          setState(() {
                            if (index != -1) {
                              cart[index].quantity += quantity;
                            } else {
                              cart.add(newOrder);
                            }
                            // Reset quantity after adding
                            quantity = 1;
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  '☕ Added $quantity x ${drink.name} ($selectedSize)'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        child: const Text(
                          'Add Drink',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // CART + CHECKOUT
              if (cart.isNotEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Order',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...cart.asMap().entries.map(
                        (entry) {
                          final order = entry.value;
                          final cartIndex = entry.key;
                          
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Quantity controls
                                  Column(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.add),
                                        onPressed: () {
                                          setState(() => order.quantity++);
                                        },
                                        iconSize: 20,
                                      ),
                                      Text(
                                        order.quantity.toString(),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.remove),
                                        onPressed: order.quantity > 1
                                            ? () {
                                                setState(() => order.quantity--);
                                              }
                                            : null,
                                        iconSize: 20,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 12),
                                  // Drink details
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${order.drink.name} (${order.size})',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Sweet ${order.sweetness}% | Ice ${order.ice}%${order.notes.isNotEmpty ? '\nNote: ${order.notes}' : ''}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '\$${order.totalPrice.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF846046),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Delete button
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    color: Colors.red,
                                    onPressed: () {
                                      setState(() {
                                        cart.removeAt(cartIndex);
                                      });
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('Item removed'),
                                          duration: Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      const Divider(thickness: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                '\$${cartTotal.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF846046),
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF846046),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => OrderPayment(
                                    userId: widget.userId,
                                    orders: cart,
                                    orderType: orderType,
                                    arrivalTime: arrivalTime,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'Checkout',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
