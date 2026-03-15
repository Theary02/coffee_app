import 'package:flutter/material.dart';
import '../screens/users/coverpage.dart';
import '../screens/users/loginscreeen.dart';
import '../screens/users/map.dart';

class Routes {
  static const cover = '/';
  static const login = '/login';
  static const map = '/map';
  static const cart = '/cart';
  static const favoriteView = '/favoriteview';

  static const coffeeOrder = '/coffeeorder';
  static const orderPayment = '/payment';

  static final Map<String, WidgetBuilder> pages = {
  cover: (context) => const CoverPage(),
  login: (context) => const LoginScreen(),
  map: (context) => const RuppMapScreen(),

};
}
