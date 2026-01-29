import 'package:flutter/material.dart';
import '../constants/app_image.dart';
import 'cart.dart';

class CoffeeOrderScreen extends StatefulWidget {
  const CoffeeOrderScreen({super.key});

  @override
  State<CoffeeOrderScreen> createState() => _CoffeeOrderScreenState();
}

class _CoffeeOrderScreenState extends State<CoffeeOrderScreen> {
  int currentIndex = 0;
  String selectedSize = 'M';
  bool slideFromRight = true;

  int sweetness = 100;
  int ice = 100;
  final TextEditingController notesController = TextEditingController();

  final List<DrinkOrder> cart = [];

  double get cartTotal =>
      cart.fold(0, (sum, item) => sum + item.totalPrice);

  void resetCustomization() {
    sweetness = 100;
    ice = 100;
    notesController.clear();
    selectedSize = 'M';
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
                      child: Image.asset(
                        drink.image,
                        key: ValueKey(drink.image),
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),

                    // LEFT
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
                                  resetCustomization();
                                });
                              }
                            : null,
                      ),
                    ),

                    // RIGHT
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
                                  resetCustomization();
                                });
                              }
                            : null,
                      ),
                    ),
                  ],
                ),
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

                    // SIZE
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: drink.prices.keys.map((size) {
                        final isSelected = size == selectedSize;
                        return GestureDetector(
                          onTap: () {
                            setState(() => selectedSize = size);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF846046)
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              size,
                              style: TextStyle(
                                color:
                                    isSelected ? Colors.white : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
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
                      onChanged: (value) {
                        setState(() => sweetness = value.toInt());
                      },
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
                      onChanged: (value) {
                        setState(() => ice = value.toInt());
                      },
                    ),

                    // NOTES
                    TextField(
                      controller: notesController,
                      decoration: InputDecoration(
                        hintText: 'Notes (e.g. less sugar, oat milk)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ADD BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF846046),
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            final newOrder = DrinkOrder(
                              drink: drink,
                              size: selectedSize,
                              sweetness: sweetness,
                              ice: ice,
                              notes: notesController.text,
                            );

                            final index = cart.indexWhere(
                              (item) => item.isSameAs(newOrder),
                            );

                            if (index != -1) {
                              cart[index].quantity++;
                            } else {
                              cart.add(newOrder);
                            }
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  '☕ Added ${drink.name} ($selectedSize)'),
                            ),
                          );
                        },
                        child: const Text(
                          'Add Drink',
                          style:
                              TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // CART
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
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),

                      ...cart.map((order) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // QUANTITY CONTROLS
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove),
                                    onPressed: order.quantity > 1
                                        ? () {
                                            setState(() => order.quantity--);
                                          }
                                        : null,
                                  ),
                                  Text(
                                    order.quantity.toString(),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add),
                                    onPressed: () {
                                      setState(() => order.quantity++);
                                    },
                                  ),
                                ],
                              ),

                              const SizedBox(width: 8),

                              // DRINK INFO
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${order.drink.name} (${order.size})',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Sweet ${order.sweetness}% | Ice ${order.ice}%'
                                      '${order.notes.isNotEmpty ? '\nNote: ${order.notes}' : ''}',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '\$${order.totalPrice.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),

                              // PRICE + DELETE
                              Column(
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      order.isFavorite
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: order.isFavorite
                                          ? Colors.red
                                          : Colors.grey,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        order.isFavorite = !order.isFavorite;
                                      });
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () {
                                      setState(() => cart.remove(order));
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),

                      const Divider(thickness: 1),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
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
                                  builder: (context) => CartScreen(),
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
