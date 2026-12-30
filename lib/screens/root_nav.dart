import 'package:flutter/material.dart';
import '../theme.dart';
import 'home.dart';
import 'withdraw.dart';
import 'cards.dart';
import 'profile.dart';

class RootNav extends StatefulWidget {
  const RootNav({super.key});
  @override
  State<RootNav> createState() => _RootNavState();
}

class _RootNavState extends State<RootNav> {
  int _i = 0;
  final _pages = const [HomeScreen(), WithdrawScreen(), CardsScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(decoration: appBackground(), child: SafeArea(bottom: false, child: _pages[_i])),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.card,
          border: Border(top: BorderSide(color: Colors.white10)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: Colors.transparent,
            indicatorColor: AppColors.purple.withOpacity(0.25),
            labelTextStyle: WidgetStateProperty.all(
                const TextStyle(fontSize: 11, color: AppColors.textDim, fontWeight: FontWeight.w600)),
          ),
          child: NavigationBar(
            selectedIndex: _i,
            height: 64,
            onDestinationSelected: (v) => setState(() => _i = v),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined, color: AppColors.textDim), selectedIcon: Icon(Icons.home, color: AppColors.purpleLight), label: 'Asosiy'),
              NavigationDestination(icon: Icon(Icons.north_east, color: AppColors.textDim), selectedIcon: Icon(Icons.north_east, color: AppColors.purpleLight), label: 'Pul yechish'),
              NavigationDestination(icon: Icon(Icons.credit_card_outlined, color: AppColors.textDim), selectedIcon: Icon(Icons.credit_card, color: AppColors.purpleLight), label: 'Kartalar'),
              NavigationDestination(icon: Icon(Icons.person_outline, color: AppColors.textDim), selectedIcon: Icon(Icons.person, color: AppColors.purpleLight), label: 'Profil'),
            ],
          ),
        ),
      ),
    );
  }
}
