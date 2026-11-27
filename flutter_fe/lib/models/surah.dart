class Surah {
  final int nomor;
  final String nama;
  final String namaLatin;
  final String arti;
  final int jumlahAyat;

  Surah({
    required this.nomor,
    this.nama = '',
    required this.namaLatin,
    required this.arti,
    this.jumlahAyat = 0,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      nomor: json['nomor'],
      nama: json['nama'] ?? '',
      namaLatin: json['namaLatin'],
      arti: json['arti'],
      jumlahAyat: json['jumlahAyat'] ?? 0,
    );
  }
}