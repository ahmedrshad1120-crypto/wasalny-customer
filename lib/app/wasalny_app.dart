import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class WasalnyApp extends StatelessWidget {
  const WasalnyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'وصلني',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _StartupPage(),
    );
  }
}

class _StartupPage extends StatelessWidget {
  const _StartupPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.electric_rickshaw, size: 76, color: AppTheme.primary),
                SizedBox(height: 16),
                Text('وصلني', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('يجري تجهيز التطبيق...', textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
