// Import Flutter material package for UI widgets
import "package:flutter/material.dart";

// Import Provider to access app-wide services/state
import "package:provider/provider.dart";

// Import app controller for localized strings
import "../core/app_controller.dart";

// Import app models, including DeviceBootstrap
import "../models/app_models.dart";

// Import app screens
import "home_screen.dart";
import "integrators_screen.dart";
import "settings_screen.dart";

// Main shell screen that holds the bottom navigation tabs
class AppShell extends StatefulWidget {

  // Constructor receives device bootstrap information
  const AppShell({super.key, required this.bootstrap});

  // Device/session information passed from startup
  final DeviceBootstrap bootstrap;

  @override
  State<AppShell> createState() => _AppShellState();
}

// State class for AppShell
class _AppShellState extends State<AppShell> {

  // Stores bootstrap data locally
  late DeviceBootstrap _bootstrap;

  // Current selected bottom navigation index
  int _index = 0;

  @override
  void initState() {
    super.initState();

    // Copy bootstrap data from widget into state
    _bootstrap = widget.bootstrap;
  }

  @override
  Widget build(BuildContext context) {

    // Get localized app strings from AppController
    final strings = context.watch<AppController>().strings;

    return Scaffold(

      // IndexedStack keeps all screens alive while switching tabs
      body: IndexedStack(
        index: _index,
        children: [

          // Home tab
          HomeScreen(
            deviceId: _bootstrap.deviceId,

            // Opens the linking tab when called from HomeScreen
            onOpenLinking: () {
              setState(() {
                _index = 1;
              });
            },
          ),

          // Link/integrators tab
          const IntegratorsScreen(),

          // Settings tab
          const SettingsScreen(),
        ],
      ),

      // Bottom navigation bar
      bottomNavigationBar: BottomNavigationBar(

        // Current selected tab
        currentIndex: _index,

        // Changes selected tab when user taps an item
        onTap: (value) {
          setState(() {
            _index = value;
          });
        },

        // Navigation items
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_rounded),
            label: strings.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.link_rounded),
            label: strings.link,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_rounded),
            label: strings.settings,
          ),
        ],
      ),
    );
  }
}
