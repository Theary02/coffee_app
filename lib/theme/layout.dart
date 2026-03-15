import 'package:flutter/material.dart';

class AppLayout {
  static late double width;
  static late double height;

  static void init(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height;
  }

  static double w(double percent) => width * percent;
  static double h(double percent) => height * percent;
}
