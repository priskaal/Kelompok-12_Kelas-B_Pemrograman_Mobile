// Muh. Zayyaan Dzakwan Y | D12141029
// Program ini:
// 1. Menyimpan daftar harga
// 2. Menyimpan daftar belanjaan
// 3. Menentukan case diskon belanjaan
// 4. Menampilkan total akhir belanjaan

// 1. Daftar harga (Map: nama barang -> harga per item dalam rupiah)
const Map<String, int> daftarHarga = {
  'Beras 5kg': 70000,
  'Minyak Goreng 2L': 38000,
  'Telur 1kg': 28000,
  'Gula 1kg': 17000,
  'Kopi Bubuk': 25000,
  'Susu UHT': 18000,
  'Mie Instan': 3500,
};

// 2. Daftar belanjaan (Map: nama barang -> jumlah yang dibeli)
const Map<String, int> daftarBelanjaan = {
  'Beras 5kg': 2,
  'Minyak Goreng 2L': 1,
  'Telur 1kg': 2,
  'Mie Instan': 10,
  'Sabun Cuci': 1, // tidak ada di daftar harga, akan dilewati
};

// Menghitung subtotal belanjaan (harga x jumlah) dari semua barang
int hitungSubtotal(Map<String, int> belanjaan, Map<String, int> harga) {
  int subtotal = 0;

  belanjaan.forEach((nama, jumlah) {
    final int? hargaSatuan = harga[nama];

    if (hargaSatuan == null) {
      print('  [!] "$nama" tidak ada di daftar harga, dilewati.');
    } else {
      subtotal += hargaSatuan * jumlah;
    }
  });

  return subtotal;
}

// 3. Menentukan case diskon (dalam persen) berdasarkan subtotal
int tentukanDiskon(int subtotal) {
  if (subtotal >= 500000) {
    return 20; // Case 1: belanja >= Rp500.000
  } else if (subtotal >= 250000) {
    return 15; // Case 2: belanja >= Rp250.000
  } else if (subtotal >= 100000) {
    return 10; // Case 3: belanja >= Rp100.000
  } else if (subtotal > 0) {
    return 5; // Case 4: belanja di bawah Rp100.000
  } else {
    return 0; // Case 5: tidak ada belanjaan valid
  }
}

// Mengubah angka menjadi format rupiah, contoh: 1500000 -> Rp1.500.000
String formatRupiah(int angka) {
  final String teks = angka.toString();
  final StringBuffer hasil = StringBuffer();

  for (int i = 0; i < teks.length; i++) {
    if (i > 0 && (teks.length - i) % 3 == 0) {
      hasil.write('.');
    }
    hasil.write(teks[i]);
  }

  return 'Rp$hasil';
}

// 4. Menampilkan rincian dan total akhir belanjaan
void tampilkanStruk(int subtotal, int persenDiskon) {
  final int potongan = subtotal * persenDiskon ~/ 100;
  final int totalAkhir = subtotal - potongan;
  final bool dapatDiskon = persenDiskon > 0;

  print('');
  print('========== STRUK BELANJA ==========');
  print('Subtotal      : ${formatRupiah(subtotal)}');

  if (dapatDiskon) {
    print('Diskon ($persenDiskon%)  : -${formatRupiah(potongan)}');
  } else {
    print('Diskon        : tidak ada');
  }

  print('-----------------------------------');
  print('TOTAL AKHIR   : ${formatRupiah(totalAkhir)}');
  print('===================================');
}

void main() {
  print('Daftar Belanjaan:');
  daftarBelanjaan.forEach((nama, jumlah) {
    print('  - $nama x$jumlah');
  });
  print('');

  final int subtotal = hitungSubtotal(daftarBelanjaan, daftarHarga);
  final int persenDiskon = tentukanDiskon(subtotal);

  tampilkanStruk(subtotal, persenDiskon);
}
