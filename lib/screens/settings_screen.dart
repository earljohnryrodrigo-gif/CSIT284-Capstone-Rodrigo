import 'package:flutter/material.dart';

import '../theme/theme_controller.dart';

class SettingsScreen extends StatelessWidget {
  final ThemeController themeController;

  const SettingsScreen({super.key, required this.themeController});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _card(context, 'Appearance', [
            Row(
              children: [
                _modeButton(context, Icons.light_mode, 'Light', ThemeMode.light),
                const SizedBox(width: 12),
                _modeButton(context, Icons.dark_mode, 'Dark', ThemeMode.dark),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              children: List.generate(ThemeController.accentColors.length, (i) {
                final color = ThemeController.accentColors[i];
                final selected = themeController.accentIndex == i;
                return GestureDetector(
                  onTap: () => themeController.setAccent(i),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? Theme.of(context).colorScheme.onSurface : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: selected ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                  ),
                );
              }),
            ),
          ]),
          const SizedBox(height: 16),
          _card(context, 'Application Preferences', [
            SwitchListTile(
              title: const Text('Animation Effects'),
              value: themeController.animationsEnabled,
              onChanged: (v) => themeController.setAnimations(v),
            ),
          ]),
          const SizedBox(height: 16),
          _card(context, 'About Application', [
            const Text('Application Name: Attendance Checker'),
            const Text('Version: 1.0.0'),
            const Text('Platform: Flutter'),
            const Text('Database: Firebase Firestore'),
            const Text('Purpose: QR-Based Attendance Management'),
          ]),
          const SizedBox(height: 16),
          _card(context, 'Help & Information', [
            const Text('How to Use the Application'),
            const Text('How Student QR Attendance Works'),
            const Text('How Teachers Generate QR Codes'),
            const Text('Frequently Asked Questions'),
          ]),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _modeButton(BuildContext context, IconData icon, String label, ThemeMode mode) {
    final selected = themeController.mode == mode;
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: () => themeController.setMode(mode),
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? Theme.of(context).colorScheme.primaryContainer : null,
        ),
      ),
    );
  }
}
