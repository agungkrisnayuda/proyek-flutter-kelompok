import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyek_flutter_kelompok/models/presensi.dart';
import 'package:proyek_flutter_kelompok/screens/presensi_widgets.dart';
import 'package:proyek_flutter_kelompok/screens/peserta_form_screen.dart';

void main() {
  group('Model Presensi & Rekap', () {
    test('PesertaPresensi.fromMap mengonversi status hadir 0/1 ke bool', () {
      final hadir = PesertaPresensi.fromMap({
        'pendaftaran_id': 1,
        'peserta_id': 10,
        'nim': '2401010022',
        'nama': 'Anjuna',
        'prodi': 'Sistem Informasi',
        'hadir': 1,
      });
      final belum = PesertaPresensi.fromMap({
        'pendaftaran_id': 2,
        'peserta_id': 11,
        'nim': '2401010030',
        'nama': 'Agung',
        'prodi': 'Sistem Informasi',
        'hadir': 0,
      });

      expect(hadir.hadir, isTrue);
      expect(belum.hadir, isFalse);
    });

    test('RekapEvent menghitung belumHadir, persentase, dan aman saat 0 pendaftar', () {
      final kosong = RekapEvent.fromMap({
        'id': 1,
        'nama': 'Seminar AI',
        'tanggal': '2099-01-10',
        'jam': '09:00',
        'lokasi': 'Aula',
        'kuota': 50,
        'terdaftar': 0,
        'total_pendaftar': 0,
        'total_hadir': 0,
      });
      expect(kosong.belumHadir, 0);
      expect(kosong.persentaseHadir, 0);
      expect(kosong.rasioHadir, 0);

      final terisi = RekapEvent.fromMap({
        'id': 2,
        'nama': 'Workshop Flutter',
        'tanggal': '2025-01-10',
        'jam': '13:00',
        'lokasi': 'Lab Data',
        'kuota': 30,
        'terdaftar': 4,
        'total_pendaftar': 4,
        'total_hadir': 3,
      });
      expect(terisi.belumHadir, 1);
      expect(terisi.persentaseHadir, 75.0);
      expect(terisi.rasioHadir, 0.75);
      expect(terisi.event.isSelesai, isTrue);
    });

    test('DashboardRingkasan menghitung persentase rata-rata dengan aman', () {
      const kosong = DashboardRingkasan();
      expect(kosong.persentaseKehadiranRataRata, 0);
      expect(kosong.rasioKehadiran, 0);

      const berisi = DashboardRingkasan(
        eventAkanDatang: 2,
        totalEvent: 3,
        totalPeserta: 15,
        totalPendaftar: 10,
        totalHadir: 5,
      );
      expect(berisi.persentaseKehadiranRataRata, 50.0);
      expect(berisi.rasioKehadiran, 0.5);
    });
  });

  group('Widget Presensi & Validasi Form', () {
    testWidgets('KehadiranProgress & EventStatusBadge menampilkan teks benar',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                EventStatusBadge(isSelesai: false),
                EventStatusBadge(isSelesai: true),
                KehadiranProgress(hadir: 3, pendaftar: 4),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Akan Datang'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);
      expect(find.text('Hadir: 3 / 4 pendaftar'), findsOneWidget);
      expect(find.text('75.0%'), findsOneWidget);
    });

    testWidgets('PesertaFormScreen memvalidasi NIM wajib dan harus angka',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: PesertaFormScreen()),
      );

      await tester.tap(find.text('Simpan'));
      await tester.pump();
      expect(find.text('NIM wajib diisi'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'NIM'),
        'abc123',
      );
      await tester.tap(find.text('Simpan'));
      await tester.pump();
      expect(find.text('NIM harus berupa angka'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'NIM'),
        '2401010022',
      );
      await tester.tap(find.text('Simpan'));
      await tester.pump();
      expect(find.text('NIM harus berupa angka'), findsNothing);
    });
  });
}
