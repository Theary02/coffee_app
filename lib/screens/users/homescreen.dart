import 'package:flutter/material.dart';
import '../../models/drink.dart';
import '../../theme/color.dart';
import '../../theme/padding.dart';
import '../../theme/text.dart';
import 'coffee_order.dart';
import 'top_up_qr.dart';
import '../../services/drinks_service.dart';
import '../../routes/routes.dart';

class HomeScreen extends StatefulWidget {
  final int userId;
  const HomeScreen({super.key, required this.userId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DrinkService drinkService = DrinkService();
  bool isLoading = true;
  List<Drink> drinks = [];

  String address = '121, Street 1986, Phnom Penh';
  double lat = 11.5680;
  double lng = 104.8885;

  final List<String> categories = ['ALL', 'HOT', 'ICED', 'FRAPPED'];
  int selectedCategory = 0;

  final PageController pageController = PageController();
  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    pageController.addListener(() {
      setState(() {
        currentPage = pageController.page!.round();
      });
    });
    fetchDrinks();
  }

  Future<void> fetchDrinks() async {
    final result = await drinkService.fetchAllDrinks();
    setState(() {
      drinks = (result as List).map((item) => Drink.fromMap(item)).toList();
      isLoading = false;
    });
  }

  List<Drink> get filteredDrinks {
    if (selectedCategory == 0) return drinks;
    String selected = categories[selectedCategory];
    return drinks.where((d) => d.category.toUpperCase() == selected).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(AppPadding.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                _buildLocation(),
                const SizedBox(height: 20),
                _buildSlider(),
                const SizedBox(height: 20),
                _buildCategories(),
                const SizedBox(height: 20),
                _buildCoffeeGrid(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLocation() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () async {
              final result = await Navigator.pushNamed(
                context,
                Routes.map,
                arguments: {'address': address, 'lat': lat, 'lng': lng},
              );
              if (result != null && result is Map<String, dynamic>) {
                setState(() {
                  address = result['address'];
                  lat = result['lat'];
                  lng = result['lng'];
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5))
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on, size: 20, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(
                    address,
                    style: AppText.body.copyWith(fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  )),
                  const Icon(Icons.keyboard_arrow_down)
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => TopUpScreen(userId: widget.userId)),
            );
          },
          child: Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
                color: AppColors.primary, borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.qr_code_rounded, color: Colors.white, size: 28),
          ),
        )
      ],
    );
  }

  Widget _buildSlider() {
    return Column(
      children: [
        Container(
          height: 170,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(30)),
          child: PageView(
            controller: pageController,
            children: [
              _sliderImage('assets/images/sl1.jpg'),
              _sliderImage('assets/images/sl2.jpg'),
              _sliderImage('assets/images/sl3.jpg'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 8,
              width: currentPage == index ? 22 : 8,
              decoration: BoxDecoration(
                color: currentPage == index ? AppColors.primary : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            );
          }),
        )
      ],
    );
  }

  Widget _sliderImage(String path) {
    return ClipRRect(borderRadius: BorderRadius.circular(30), child: Image.asset(path, fit: BoxFit.cover));
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 42,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final isActive = selectedCategory == index;
          return GestureDetector(
            onTap: () => setState(() => selectedCategory = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3))
                        ]
                      : []),
              child: Center(
                  child: Text(categories[index],
                      style: TextStyle(
                          color: isActive ? Colors.white : AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14))),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCoffeeGrid() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (filteredDrinks.isEmpty) return const Center(child: Text("No drinks found"));

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredDrinks.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.68),
      itemBuilder: (context, index) => _coffeeItem(filteredDrinks[index]),
    );
  }

  Widget _coffeeItem(Drink drink) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => CoffeeOrderScreen(userId: widget.userId, drink: drink, drinks: drinks)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))
        ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              child: Image.network(
              drink.image,
              width: 230,
              height: 180,
              alignment: Alignment.center,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 230,
                  height: 180,
                  alignment: Alignment.center,
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.local_cafe, color: Colors.white),
                );
              },
            )
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(drink.name,
                      style: AppText.subtitle.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Text("S: \$${drink.prices['S']}   M: \$${drink.prices['M']}   L: \$${drink.prices['L']}",
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13))
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}