import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/presensi.dart';
import '../services/auth_service.dart';
import '../services/presensi_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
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
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.cs.outlineVariant)),
        ),
        child: NavigationBar(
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
    final r = _ringkasan;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Column(
          children: [
            _HeroHeader(
              nama: _nama.isEmpty ? 'Panitia' : _nama,
              onLogout: _logout,
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                        children: [
                          const SectionTitle('Ringkasan Data'),
                          const SizedBox(height: 12),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _StatCard(
                                    icon: Icons.event_outlined,
                                    label: 'Event Akan Datang',
                                    value: '${r.eventAkanDatang}',
                                    note: 'Dari ${r.totalEvent} total event',
                                    onTap: () => widget.onNavigateTab(1),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _StatCard(
                                    icon: Icons.how_to_reg_outlined,
                                    label: 'Total Pendaftar',
                                    value: '${r.totalPendaftar}',
                                    note:
                                        '${r.totalPeserta} peserta di data master',
                                    onTap: () => widget.onNavigateTab(2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          _AttendanceCard(
                            persen: r.persentaseKehadiranRataRata,
                            rasio: r.rasioKehadiran,
                            keterangan: r.totalPendaftar == 0
                                ? 'Belum ada data pendaftar'
                                : '${r.totalHadir} dari '
                                    '${r.totalPendaftar} pendaftar hadir',
                            onTap: () => widget.onNavigateTab(3),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  final String nama;
  final VoidCallback onLogout;

  const _HeroHeader({required this.nama, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final tt = context.tt;
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: context.heroGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -40,
            top: -50,
            child: _Circle(170, Color(0x14FFFFFF)),
          ),
          const Positioned(
            right: 70,
            bottom: -70,
            child: _Circle(120, Color(0x0DFFFFFF)),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 8, 26),
              child: Row(
                children: [
                  const LogoTile(size: 52, mark: true),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, $nama!',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tt.titleLarge?.copyWith(color: Colors.white),
                        ),
                        Text(
                          'Ringkasan Aplikasi Campus Event',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tt.bodySmall?.copyWith(
                            color: const Color(0xCCFFFFFF),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const ThemeToggleButton(color: Colors.white),
                  IconButton(
                    tooltip: 'Keluar',
                    color: Colors.white,
                    icon: const Icon(Icons.logout),
                    onPressed: onLogout,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  final double size;
  final Color color;

  const _Circle(this.size, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String note;
  final VoidCallback onTap;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.note,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(
            icon: icon,
            background: cs.primaryContainer,
            foreground: cs.primary,
          ),
          const SizedBox(height: 14),
          Text(value, style: tt.headlineMedium),
          const SizedBox(height: 2),
          Text(
            label,
            style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 2),
          Text(note, style: tt.bodySmall),
        ],
      ),
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  final double persen;
  final double rasio;
  final String keterangan;
  final VoidCallback onTap;

  const _AttendanceCard({
    required this.persen,
    required this.rasio,
    required this.keterangan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            height: 92,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: rasio,
                  strokeWidth: 10,
                  strokeCap: StrokeCap.round,
                  color: cs.secondary,
                  backgroundColor: cs.secondaryContainer,
                ),
                Center(
                  child: Text(
                    '${persen.toStringAsFixed(1)}%',
                    style: tt.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Persentase Kehadiran Rata-rata', style: tt.titleMedium),
                const SizedBox(height: 4),
                Text(keterangan, style: tt.bodySmall),
                const SizedBox(height: 10),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat rekap',
                      style: tt.labelLarge?.copyWith(
                        color: cs.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 18, color: cs.primary),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
