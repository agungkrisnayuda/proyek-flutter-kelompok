import 'package:flutter/material.dart';
import '../models/presensi.dart';
import '../services/auth_service.dart';
import '../services/presensi_service.dart';
import 'event_screen.dart';
import 'login_screen.dart';
import 'peserta_screen.dart';
import 'presensi_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final body = switch (_index) {
      0 => _DashboardTab(
          onNavigateTab: (i) => setState(() => _index = i),
        ),
      1 => const EventScreen(),
      2 => const PesertaScreen(),
      _ => const PresensiScreen(),
    };

    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Event',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Peserta',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check),
            label: 'Presensi',
          ),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;

  const _DashboardTab({required this.onNavigateTab});

  @override
  State<_DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<_DashboardTab> {
  String _nama = '';
  DashboardRingkasan _ringkasan = const DashboardRingkasan();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final nama = await AuthService.currentName();
    final ringkasan = await PresensiService.getDashboardRingkasan();
    if (!mounted) return;
    setState(() {
      _nama = nama ?? '';
      _ringkasan = ringkasan;
      _loading = false;
    });
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: scheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: scheme.primary,
                            foregroundColor: scheme.onPrimary,
                            child: const Icon(Icons.event_available),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Halo, ${_nama.isEmpty ? 'Panitia' : _nama}!',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: scheme.onPrimaryContainer,
                                      ),
                                ),
                                Text(
                                  'Ringkasan Aplikasi Event Kampus',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: scheme.onPrimaryContainer,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Ringkasan Data',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  _RingkasanCard(
                    icon: Icons.event,
                    judul: 'Event Akan Datang',
                    nilai: '${_ringkasan.eventAkanDatang}',
                    keterangan: 'Dari ${_ringkasan.totalEvent} total event',
                    onTap: () => widget.onNavigateTab(1),
                  ),
                  const SizedBox(height: 8),
                  _RingkasanCard(
                    icon: Icons.how_to_reg,
                    judul: 'Total Pendaftar',
                    nilai: '${_ringkasan.totalPendaftar}',
                    keterangan:
                        '${_ringkasan.totalPeserta} peserta di data master',
                    onTap: () => widget.onNavigateTab(2),
                  ),
                  const SizedBox(height: 8),
                  _RingkasanCard(
                    icon: Icons.fact_check,
                    judul: 'Persentase Kehadiran Rata-rata',
                    nilai:
                        '${_ringkasan.persentaseKehadiranRataRata.toStringAsFixed(1)}%',
                    keterangan: _ringkasan.totalPendaftar == 0
                        ? 'Belum ada data pendaftar'
                        : '${_ringkasan.totalHadir} dari '
                            '${_ringkasan.totalPendaftar} pendaftar hadir',
                    progress: _ringkasan.rasioKehadiran,
                    onTap: () => widget.onNavigateTab(3),
                  ),
                ],
              ),
            ),
    );
  }
}

class _RingkasanCard extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String nilai;
  final String keterangan;
  final double? progress;
  final VoidCallback onTap;

  const _RingkasanCard({
    required this.icon,
    required this.judul,
    required this.nilai,
    required this.keterangan,
    required this.onTap,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.secondaryContainer,
                    foregroundColor: scheme.onSecondaryContainer,
                    child: Icon(icon),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          judul,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          keterangan,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    nilai,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: scheme.primary,
                        ),
                  ),
                ],
              ),
              if (progress != null) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(value: progress),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
