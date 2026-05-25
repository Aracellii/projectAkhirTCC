import 'package:flutter/material.dart';
import 'screens/login.dart';
import 'screens/register.dart';
import 'app_theme.dart';
import 'screens/main_nav.dart';
import 'screens/product_list_page.dart';
import 'screens/track_product.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auth Demo',
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (ctx) => const LoginPage(),
        '/register': (ctx) => const RegisterPage(),
        '/home': (ctx) => const MainNav(),
        '/track-product': (ctx) => const TrackProductPage(),
        '/products': (_) => const ProductListPage(),
      },
    );
  }
}
