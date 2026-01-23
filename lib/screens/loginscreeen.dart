import 'package:flutter/material.dart';
import '../layout.dart';
import '../theme/text.dart';
import '../theme/padding.dart';
//import '../theme/color.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AppLayout.init(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
           Positioned.fill(
              child: Image.asset(
                'assets/images/coffee.jpg',
                fit: BoxFit.cover,
              ),
            ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppPadding.medium),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Welcome back!",
                    style: AppText.title,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: AppPadding.small),

                  Text(
                    "Login to your account.",
                    style: AppText.body,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: AppPadding.large),

                  TextField(
                    decoration: InputDecoration(
                      labelText: "Username",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppPadding.medium),

                  TextField(
                    decoration: InputDecoration(
                      labelText: "Phone Number",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppPadding.large),

                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        // later: Navigator.pushNamed(context, Routes.home);
                      },
                      child: const Text("Login"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
