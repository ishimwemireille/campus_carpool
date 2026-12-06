import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_trips_screen.dart';
import 'screens/profile_screen.dart';
import 'services/store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = Store();
  await store.load();
  runApp(CampusCarpoolApp(store: store));
}

class CampusCarpoolApp extends StatelessWidget {
  const CampusCarpoolApp({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Carpool',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // Every screen below reads the same Store, and this rebuilds them all
      // whenever it changes, so the tabs never disagree with each other.
      home: ListenableBuilder(
        listenable: store,
        builder: (context, _) => store.isSignedIn
            ? RootTabs(store: store)
            : LoginScreen(store: store),
      ),
    );
  }
}

/// The three tabs a signed-in person moves between.
class RootTabs extends StatefulWidget {
  const RootTabs({super.key, required this.store});

  final Store store;

  @override
  State<RootTabs> createState() => _RootTabsState();
}

class _RootTabsState extends State<RootTabs> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(store: widget.store),
      MyTripsScreen(store: widget.store),
      ProfileScreen(store: widget.store),
    ];

    return Scaffold(
      body: screens[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Find a ride'),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: 'My trips',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
