import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modismart/main.dart';

void main() {
  testWidgets('Splash Screen menampilkan ModisMart lalu berpindah ke Auth',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ModisMartApp());
    expect(find.text('ModisMart'), findsOneWidget);
    expect(find.text('Fashion & Accessories Marketplace'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    expect(find.text('MASUK SEKARANG'), findsOneWidget);
  });

  testWidgets('TC-01 & TC-02: Login valid, password salah, dan Lupa Password',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ModisMartApp(skipSplash: true));

    // TC-02: Login dengan password salah
    await tester.enterText(
        find.widgetWithText(TextField, 'Username'), 'demo');
    await tester.enterText(
        find.widgetWithText(TextField, 'Password'), 'salah999');
    await tester.tap(find.text('MASUK SEKARANG'));
    await tester.pumpAndSettle();
    expect(find.text('Username atau password salah!'), findsOneWidget);

    // Lupa Password: reset password akun demo lalu kembalikan lagi ke '123'
    await tester.tap(find.text('Lupa Password?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset Password'), findsOneWidget);
    await tester.enterText(
        find.widgetWithText(TextField, 'Password Baru'), 'baru123');
    await tester.enterText(
        find.widgetWithText(TextField, 'Konfirmasi Password Baru'), 'baru123');
    await tester.tap(find.text('Simpan Password'));
    await tester.pumpAndSettle();

    // TC-01: Login dengan data valid (password baru)
    await tester.enterText(
        find.widgetWithText(TextField, 'Password'), 'baru123');
    await tester.tap(find.text('MASUK SEKARANG'));
    await tester.pumpAndSettle();
    expect(find.text('REKOMENDASI TERLARIS'), findsOneWidget);
  });

  testWidgets(
      'TC-03 s.d. TC-08: Pencarian, Varian, Tambah/Ubah/Hapus Keranjang, Validasi & Checkout',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ModisMartApp(skipSplash: true));

    await tester.tap(find.text('Masuk Cepat dengan Akun Demo'));
    await tester.pumpAndSettle();

    // TC-03: Pencarian produk kata kunci "Kemeja"
    await tester.enterText(
      find.byType(TextField).first,
      'Kemeja',
    );
    await tester.pumpAndSettle();
    expect(find.text('2 Produk'), findsOneWidget);
    expect(find.text('Kemeja Flanel Tartan Kotak Merah Hitam'), findsOneWidget);
    expect(find.text('Kemeja Flanel Kotak Biru Kasual'), findsOneWidget);

    // TC-04: Detail Produk - pilih varian L dan tambah ke keranjang
    await tester.tap(find.text('Kemeja Flanel Tartan Kotak Merah Hitam'));
    await tester.pumpAndSettle();
    expect(find.text('Deskripsi Produk'), findsOneWidget);

    await tester.tap(find.text('L').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Keranjang'));
    await tester.pumpAndSettle();

    // Buka Keranjang
    await tester.tap(find.byTooltip('Keranjang Belanja'));
    await tester.pumpAndSettle();
    expect(find.text('Keranjang & Checkout'), findsOneWidget);
    expect(find.text('Varian: L • Rp 85.000'), findsOneWidget);

    // TC-05: Mengubah jumlah item (klik + menjadi 2 dan total berubah)
    await tester.tap(find.byTooltip('Tambah jumlah'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Rp 170.000'), findsWidgets);

    // TC-06: Menghapus item dari keranjang (klik ikon hapus)
    await tester.tap(find.byTooltip('Hapus item'));
    await tester.pumpAndSettle();
    expect(find.text('Keranjang belanjamu masih kosong.'), findsOneWidget);

    // Tutup sheet kosong, tambah ulang 1 item untuk TC-07 & TC-08
    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Keranjang (14)'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Keranjang Belanja'));
    await tester.pumpAndSettle();

    // TC-07: Checkout tanpa alamat
    final addrField = find.widgetWithText(TextField, 'Alamat Pengiriman');
    await tester.enterText(addrField, '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('CHECKOUT (1 ITEM)'));
    await tester.pumpAndSettle();
    expect(find.text('Alamat pengiriman wajib diisi!'), findsOneWidget);

    // TC-08: Checkout berhasil dengan alamat valid
    await tester.enterText(addrField, 'Jl. Soekarno Hatta No. 9, Malang');
    await tester.pumpAndSettle();
    await tester.tap(find.text('CHECKOUT (1 ITEM)'));
    await tester.pumpAndSettle();

    expect(find.text('Kirim / Lacak Paket'), findsWidgets);
    await tester.tap(find.text('Kirim / Lacak Paket').first);
    await tester.pumpAndSettle();
    expect(find.text('Pesanan Diterima'), findsOneWidget);
  });

  testWidgets('Compatibility Testing: Layar kecil 360x640 dan besar 412x915',
      (WidgetTester tester) async {
    for (final size in [const Size(360, 640), const Size(412, 915)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(const ModisMartApp(skipSplash: true));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Masuk Cepat dengan Akun Demo'));
      await tester.pumpAndSettle();

      expect(find.text('REKOMENDASI TERLARIS'), findsOneWidget);

      await tester.tap(find.text('+ Keranjang (18)'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Keranjang Belanja'));
      await tester.pumpAndSettle();

      expect(find.text('Keranjang & Checkout'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pumpAndSettle();
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
