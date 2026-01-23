import 'package:flutter/material.dart';
import '../layout.dart';
import '../theme/text.dart';
import '../theme/padding.dart';
import '../theme/color.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AppLayout.init(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(AppPadding.medium),
        child: Center(
          child: Text('Cover Page', style: AppText.title),
        ),
      ),
    );
  }
}
