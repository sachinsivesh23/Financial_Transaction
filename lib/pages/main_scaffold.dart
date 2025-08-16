// lib/pages/main_scaffold.dart
import 'package:flutter/material.dart';
import 'home_page.dart';
import 'transactions_pages.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selected = 0;
  final _pages = <Widget>[const HomePage(), const TransactionsPage()];

  @override
  Widget build(BuildContext context) {
    // Determine a semi-transparent color based on the current theme
    // You can adjust the opacity (0.0 for fully transparent, 1.0 for fully opaque)
    final bottomNavBarColor = Theme.of(context).bottomAppBarTheme.color?.withOpacity(0.8) ?? Theme.of(context).colorScheme.surface.withOpacity(0.8);


    return Scaffold(
        body: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: _pages[_selected]),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: bottomNavBarColor, // Apply the semi-transparent color
          currentIndex: _selected,
          onTap: (i) => setState(() => _selected = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Transactions')
          ],
        ));
  }
}
