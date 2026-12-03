import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'event_screen.dart';
import 'peserta_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FutureBuilder<String?>(
              future: AuthService.currentName(),
              builder: (context, snapshot) => Text('Halo, ${snapshot.data ?? ''}!'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EventScreen()),
              ),
              child: const Text('Kelola Event'),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PesertaScreen()),
              ),
              child: const Text('Kelola Peserta'),
            ),
          ],
        ),
      ),
    );
  }
}