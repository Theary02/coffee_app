import 'package:flutter/material.dart';
import 'screens/coverpage.dart';
import 'screens/loginscreeen.dart';
import 'screens/homescreen.dart';
import 'screens/map.dart';
import 'screens/coffee_order.dart';
import 'screens/favorite.dart';
import 'screens/favorite_view.dart';
import 'screens/cart.dart';
import 'screens/create_order.dart';
import 'screens/payment.dart';
import 'screens/order_done.dart';
import 'screens/profile.dart';
import 'screens/order_detail.dart';

class Routes {
  static const cover = '/';
  static const login = '/login';
  static const home = '/home';
  static const map = '/map';
  static const coffeeOrder = '/coffee-order';
  static const favorite = '/favorite';
  static const favoriteView = '/favorite-view';
  static const cart = '/cart';
  static const createOrder = '/create-order';
  static const payment = '/payment';
  static const orderDone = '/order-done';
  static const profile = '/profile';
  static const orderDetail = '/order-detail';

  static final Map<String, WidgetBuilder> pages = {
    cover: (context) => const CoverPage(),
    login: (context) => const LoginScreen(),
    home: (context) => const HomeScreen(),
    map: (context) => const MapScreen(),
    coffeeOrder: (context) => const CoffeeOrderScreen(),
    favorite: (context) => const FavoriteScreen(),
    favoriteView: (context) => const FavoriteViewScreen(),
    cart: (context) => const CartScreen(),
    createOrder: (context) => const CreateOrderScreen(),
    payment: (context) => const PaymentScreen(),
    orderDone: (context) => const OrderDoneScreen(),
    profile: (context) => const ProfileScreen(),
    orderDetail: (context) => const OrderDetailScreen(),
  };
}
