class Peserta {
  final int? id;
  final String nim;
  final String nama;
  final String prodi;

  Peserta({
    this.id,
    required this.nim,
    required this.nama,
    required this.prodi,
  });

  factory Peserta.fromMap(Map<String, dynamic> m) => Peserta(
        id: m['id'] as int,
        nim: m['nim'] as String,
        nama: m['nama'] as String,
        prodi: m['prodi'] as String,
      );

  Map<String, dynamic> toMap() => {'nim': nim, 'nama': nama, 'prodi': prodi};
}