import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modismart/main.dart';

void main() {
  testWidgets('Demo login, filter, add to cart, checkout, and order flow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ModisMartApp());

    // 1. Auth screen renders and Demo login enters Marketplace
    expect(find.text('ModisMart'), findsOneWidget);
    await tester.tap(find.text('Masuk Cepat dengan Akun Demo'));
    await tester.pumpAndSettle();

    expect(find.text('REKOMENDASI TERLARIS'), findsOneWidget);
    expect(find.text('14 Produk'), findsOneWidget);

    // 2. Filter by category "Tas & Sepatu"
    await tester.tap(find.text('Tas & Sepatu'));
    await tester.pumpAndSettle();
    expect(find.text('4 Produk'), findsOneWidget);
    expect(
        find.text('Tas Kulit Selempang & Handbag Premium'), findsOneWidget);

    // 3. Open Product Detail and add to cart
    await tester.tap(find.text('Tas Kulit Selempang & Handbag Premium'));
    await tester.pumpAndSettle();
    expect(find.text('Deskripsi Produk'), findsOneWidget);

    await tester.tap(find.text('+ Keranjang'));
    await tester.pumpAndSettle();

    // 4. Open Cart & Checkout
    await tester.tap(find.byTooltip('Keranjang Belanja'));
    await tester.pumpAndSettle();
    expect(find.text('Keranjang & Checkout'), findsOneWidget);
    expect(find.text('CHECKOUT (1 ITEM)'), findsOneWidget);

    await tester.tap(find.text('CHECKOUT (1 ITEM)'));
    await tester.pumpAndSettle();

    // 5. Switched to Pesanan Saya with newly created order
    expect(find.text('Kirim / Lacak Paket'), findsWidgets);
    await tester.tap(find.text('Kirim / Lacak Paket').first);
    await tester.pumpAndSettle();

    expect(find.text('Pesanan Diterima'), findsOneWidget);
    await tester.tap(find.text('Pesanan Diterima'));
    await tester.pumpAndSettle();

    expect(find.text('Beri Nilai'), findsOneWidget);
  });
}
