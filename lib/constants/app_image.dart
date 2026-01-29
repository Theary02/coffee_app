
// import your image constants
class AppImages {
  static const String latte = 'assets/images/latte.png';
  static const String americano = 'assets/images/americano.png';
  static const String mocha = 'assets/images/latte.png'; // if exists
}

class Drink {
  final String name;
  final String description;
  final String image;
  final Map<String, double> prices;
  final double rating;

  Drink({
    required this.name,
    required this.description,
    required this.image,
    required this.prices,
    this.rating = 0,
  });
}

class DrinkOrder {
  final Drink drink;
  String size;
  int quantity;
  int sweetness; // 0–100
  int ice;       // 0–100
  String notes;
  bool isFavorite;

  DrinkOrder({
    required this.drink,
    this.size = 'M',
    this.quantity = 1,
    this.sweetness = 100,
    this.ice = 100,
    this.notes = '',
    this.isFavorite = false,
  });

  double get totalPrice => drink.prices[size]! * quantity;

  bool isSameAs(DrinkOrder other) {
    return drink.name == other.drink.name &&
        size == other.size &&
        sweetness == other.sweetness &&
        ice == other.ice &&
        notes.trim() == other.notes.trim();
  }
}

// Sample drinks now use AppImages
final List<Drink> drinks = [
  Drink(
    name: 'Latte ☕',
    description: 'Smooth espresso with steamed milk',
    image: AppImages.latte,
    prices: {'S': 3.5, 'M': 4.5, 'L': 5.5},
    rating: 4.8,
  ),
  Drink(
    name: 'Americano ☕',
    description: 'Espresso with hot water',
    image: AppImages.americano,
    prices: {'S': 3.8, 'M': 4.8, 'L': 5.8},
    rating: 4.6,
  ),
  Drink(
    name: 'Mocha 🍫',
    description: 'Espresso with chocolate and milk',
    image: AppImages.mocha,
    prices: {'S': 4.0, 'M': 5.0, 'L': 6.0},
    rating: 4.7,
  ),
];
