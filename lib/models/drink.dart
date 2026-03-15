import 'package:flutter/material.dart';

class Drink {
  final int id;
  final String name;
  final String description;
  final String image;
  final Map<String, double> prices;
  final double rating;
  final int categoryId;
  final String category;

  Drink({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    required this.prices,
    required this.rating,
    required this.categoryId,
    required this.category,
  });

  factory Drink.fromMap(Map<String, dynamic> map) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return Drink(
      id: map['id'] ?? 0,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      image: map['image'] ?? '',
      rating: parseDouble(map['rating']),
      prices: {
        'S': parseDouble(map['price_s']),
        'M': parseDouble(map['price_m']),
        'L': parseDouble(map['price_l']),
      },
      categoryId: map['category_id'] ?? 0,
      category: map['category_name'] ?? 'ALL',
    );
  }
}

// CART
List<DrinkOrder> cart = [];

void addToCartReorder(Drink drink, String size, int sweetness, int ice, String notes) {
  cart.add(
    DrinkOrder(
      drink: drink,
      size: size,
      sweetness: sweetness,
      ice: ice,
      notes: notes,
    ),
  );
}

// PAYMENT METHODS
bool isExpanded = false;
String selectedMethod = "TOP_UP";
final List<Map<String, dynamic>> paymentMethods = [
  {"name": "TOP_UP", "icon": Icons.phone_iphone},
  {"name": "ABA BANK", "icon": Icons.account_balance},
  {"name": "VISA / MasterCard", "icon": Icons.credit_card},
  {"name": "Cash", "icon": Icons.money},
];

class DrinkOrder {
  final Drink drink;
  String size;
  int quantity;
  int sweetness;
  int ice;
  String notes;

  DrinkOrder({
    required this.drink,
    this.size = 'M',
    this.quantity = 1,
    this.sweetness = 100,
    this.ice = 100,
    this.notes = '',
  });

  double get totalPrice => drink.prices[size]! * quantity;

  Map<String, dynamic> toMap() {
    return {
      'drink_id': drink.id,
      'size': size,
      'quantity': quantity,
      'sweetness': sweetness,
      'ice': ice,
      'notes': notes,
      'price': drink.prices[size],
    };
  }

  bool isSameAs(DrinkOrder other) {
    return drink.id == other.drink.id &&
        size == other.size &&
        sweetness == other.sweetness &&
        ice == other.ice &&
        notes == other.notes;
  }
}