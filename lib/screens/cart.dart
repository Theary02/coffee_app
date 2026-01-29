import 'package:flutter/material.dart';
import 'package:project_coffee/screens/favorite.dart';
import '../theme/text.dart';
import '../theme/padding.dart';
import '../theme/color.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
 Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(AppPadding.medium),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Cover Page', style: AppText.title),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  // Navigate to favorite.dart
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const FavoriteScreen()),
                  );
                },
                child: const Text('Go to Favorite'),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  // Go back
                  Navigator.pop(context);
                },
                child: const Text('Back'),
              ),
            ],
          ),
        ),
      ),
    );
 }
}
