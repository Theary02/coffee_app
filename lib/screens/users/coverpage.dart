import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../theme/layout.dart';
import '../../routes/routes.dart';

class CoverPage extends StatefulWidget {
  const CoverPage({super.key});

  @override
  State<CoverPage> createState() => _CoverPageState();
}

class _CoverPageState extends State<CoverPage>
    with TickerProviderStateMixin {

  late AnimationController _coffeeController;

  @override
  void initState() {
    super.initState();

    _coffeeController = AnimationController(vsync: this);

    _coffeeController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        Navigator.pushReplacementNamed(context, Routes.login);
      }
    });
  }

  @override
  void dispose() {
    _coffeeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppLayout.init(context);

    const coffeeBrown = Color(0xFF634732);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              'assets/images/coffeesplash.json',
              controller: _coffeeController,
              onLoaded: (composition) {
                _coffeeController
                  ..duration = composition.duration
                  ..forward();
              },
            ),

            const SizedBox(height: 20),

            const Text(
              'C A F É',
              style: TextStyle(
                fontSize: 28,
                letterSpacing: 8,
                fontWeight: FontWeight.bold,
                color: coffeeBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
