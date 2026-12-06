import 'package:material_ui/material_ui.dart';

import '../components/ui/bottom_navigation.dart';
import 'dashboard/dashboard_screen.dart';
import 'expense/expense_screen.dart';
import 'expense_categories/expense_categories_screen.dart';
import 'payment_methods/payment_methods_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  Widget _buildSelectedPage() {
    return switch (_selectedIndex) {
      0 => const DashboardScreen(),
      1 => const ExpenseScreen(),
      2 => const ExpenseCategoriesScreen(),
      3 => const PaymentMethodsScreen(),
      _ => throw RangeError.index(_selectedIndex, const [0, 1, 2, 3]),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _buildSelectedPage(),
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
