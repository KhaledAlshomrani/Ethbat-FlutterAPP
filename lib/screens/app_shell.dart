import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../core/app_controller.dart";
import "../models/app_models.dart";
import "home_screen.dart";
import "linking_screen.dart";
import "settings_screen.dart";

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.bootstrap});

  final DeviceBootstrap bootstrap;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late DeviceBootstrap _bootstrap;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _bootstrap = widget.bootstrap;
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            deviceId: _bootstrap.deviceId,
            onOpenLinking: () {
              setState(() {
                _index = 1;
              });
            },
          ),
          const LinkingScreen(),
          SettingsScreen(
            bootstrap: _bootstrap,
            onBootstrapChanged: (value) {
              setState(() {
                _bootstrap = value;
              });
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (value) {
          setState(() {
            _index = value;
          });
        },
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
