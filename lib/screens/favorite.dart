import 'package:flutter/material.dart';
import '../constants/app_image.dart';


class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {


  final List<DrinkOrder> cart = [];

  void addDrink(Drink drink) {
    final index = cart.indexWhere((o) => o.drink.name == drink.name);
    if (index != -1) {
      setState(() => cart[index].quantity++);
    } else {
      setState(() => cart.add(DrinkOrder(drink: drink, quantity: 1)));
    }
  }

  void removeDrink(Drink drink) {
    final index = cart.indexWhere((o) => o.drink.name == drink.name);
    if (index != -1) {
      setState(() {
        if (cart[index].quantity > 1) {
          cart[index].quantity--;
        } else {
          cart.removeAt(index);
        }
      });
    }
  }

  void toggleFavorite(Drink drink) {
    final index = cart.indexWhere((o) => o.drink.name == drink.name);
    if (index != -1) {
      setState(() => cart[index].isFavorite = !cart[index].isFavorite);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu'),
        backgroundColor: const Color(0xFF846046),
      ),
      body: ListView.builder(
        itemCount: drinks.length,
        itemBuilder: (context, index) {
          final drink = drinks[index];
          final orderIndex =
              cart.indexWhere((o) => o.drink.name == drink.name);
          final quantity = orderIndex != -1 ? cart[orderIndex].quantity : 0;
          final isFavorite =
              orderIndex != -1 ? cart[orderIndex].isFavorite : true;

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      drink.image,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(drink.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text('\$${drink.prices['M']!.toStringAsFixed(2)}',
                            style: const TextStyle(color: Colors.grey)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.star,
                                size: 16, color: Colors.orange.shade400),
                            const SizedBox(width: 4),
                            Text(drink.rating.toString(),
                                style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        GestureDetector(
                          onTap: () => toggleFavorite(drink),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.grey,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      if (quantity > 0)
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => removeDrink(drink),
                        ),
                      if (quantity > 0)
                        Text(quantity.toString(),
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => addDrink(drink),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
