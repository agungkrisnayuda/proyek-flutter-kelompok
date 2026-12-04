import 'package:flutter/material.dart';
import '../widgets/app_widgets.dart';
import 'pendaftaran_tab.dart';
import 'peserta_tab.dart';

class PesertaScreen extends StatelessWidget {
  const PesertaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Peserta & Pendaftaran'),
          bottom: const AppTabBar(labels: ['Peserta', 'Pendaftaran']),
        ),
        body: const TabBarView(
          children: [
            PesertaTab(),
            PendaftaranTab(),
          ],
        ),
      ),
    );
  }
}
