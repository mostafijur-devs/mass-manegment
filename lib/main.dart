import 'package:flutter/material.dart';
import 'package:mess_manegment/providers/mess_provider.dart';
import 'package:mess_manegment/screens/contributions_screen.dart';
import 'package:mess_manegment/screens/expenses_screen.dart';
import 'package:mess_manegment/screens/meal_plans_screen.dart';
import 'package:mess_manegment/screens/members_screen.dart';
import 'package:mess_manegment/widgets/app_drawer.dart';
import 'package:provider/provider.dart';


void main() {
  // Ensures that Flutter widgets are initialized before running the app.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    // MultiProvider is used to provide multiple ChangeNotifierProviders if needed.
    // Here, we provide MessProvider to the entire application.
    ChangeNotifierProvider(
      create: (context) => MessProvider(), // Initialize MessProvider
      child: const MyApp(), // The main application widget
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mess Management App',
      theme: ThemeData(
        primarySwatch: Colors.blue, // Primary color for the app
        visualDensity: VisualDensity.adaptivePlatformDensity, // Adapts UI to platform
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue, // AppBar background color
          foregroundColor: Colors.white, // AppBar text/icon color
          elevation: 4, // Shadow below the AppBar
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.blueAccent, // FAB background color
          foregroundColor: Colors.white, // FAB icon color
        ),
        cardTheme: CardThemeData(
          elevation: 3, // Card shadow
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12), // Rounded corners for cards
          ),
          margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0), // Card margin
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8), // Rounded borders for input fields
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.blue, width: 2), // Blue border when focused
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16), // Padding inside input
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue, // ElevatedButton background color
            foregroundColor: Colors.white, // ElevatedButton text color
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), // Button padding
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8), // Rounded corners for buttons
            ),
          ),
        ),
      ),
      home: const HomeScreen(), // The initial screen of the app
      routes: {
        // Define routes for navigation
        '/members': (context) => const MembersScreen(),
        '/meal_plans': (context) => const MealPlansScreen(),
        '/expenses': (context) => const ExpensesScreen(),
        '/contributions': (context) => const ContributionsScreen(),
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mess Dashboard'),
        centerTitle: true, // Center the app bar title
      ),
      drawer: const AppDrawer(), // The navigation drawer
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome to your Mess Manager!',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey.shade800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Use the navigation drawer to manage members, meal plans, expenses, and contributions.',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.blueGrey.shade600,
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2, // Two columns for dashboard cards
                crossAxisSpacing: 16, // Spacing between columns
                mainAxisSpacing: 16, // Spacing between rows
                children: [
                  _DashboardCard(
                    title: 'Members',
                    icon: Icons.people,
                    onTap: () => Navigator.of(context).pushNamed('/members'),
                  ),
                  _DashboardCard(
                    title: 'Meal Plans',
                    icon: Icons.restaurant_menu,
                    onTap: () => Navigator.of(context).pushNamed('/meal_plans'),
                  ),
                  _DashboardCard(
                    title: 'Expenses',
                    icon: Icons.monetization_on,
                    onTap: () => Navigator.of(context).pushNamed('/expenses'),
                  ),
                  _DashboardCard(
                    title: 'Contributions',
                    icon: Icons.account_balance_wallet,
                    onTap: () => Navigator.of(context).pushNamed('/contributions'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 50, color: Theme.of(context).primaryColor),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
