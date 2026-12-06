import 'package:material_ui/material_ui.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: Colors.black,
            fontSize: 10,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
      ),
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        height: 76,
        backgroundColor: Colors.white,
        indicatorColor: Colors.black,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined, color: Colors.black),
            selectedIcon: Icon(Icons.dashboard_rounded, color: Colors.white),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined, color: Colors.black),
            selectedIcon: Icon(Icons.receipt_long_rounded, color: Colors.white),
            label: 'Expenses',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined, color: Colors.black),
            selectedIcon: Icon(Icons.category_rounded, color: Colors.white),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.credit_card_outlined, color: Colors.black),
            selectedIcon: Icon(Icons.credit_card_rounded, color: Colors.white),
            label: 'Payment Methods',
          ),
        ],
      ),
    );
  }
}
