import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero, // Remove default padding
        children: <Widget>[
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor, // Use primary color for header
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.restaurant_menu, color: Colors.white, size: 48),
                const SizedBox(height: 8),
                Text(
                  'Mess Manager',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.blueGrey),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.pop(context); // Close the drawer
              Navigator.pushReplacementNamed(context, '/'); // Navigate to home
            },
          ),
          ListTile(
            leading: const Icon(Icons.people, color: Colors.blue),
            title: const Text('Members'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/members');
            },
          ),
          ListTile(
            leading: const Icon(Icons.restaurant_menu, color: Colors.green),
            title: const Text('Meal Plans'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/meal_plans');
            },
          ),
          ListTile(
            leading: const Icon(Icons.monetization_on, color: Colors.orange),
            title: const Text('Expenses'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/expenses');
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet, color: Colors.purple),
            title: const Text('Contributions'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/contributions');
            },
          ),
        ],
      ),
    );
  }
}
