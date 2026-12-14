import 'package:flutter_test/flutter_test.dart';
import 'package:ray_store/main.dart';
import 'package:ray_store/screens/login_screen.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('RAY STORE menampilkan halaman login', (WidgetTester tester) async {
    await tester.pumpWidget(const RayStoreApp());

    // Beri waktu pemeriksaan sesi berjalan.
    await tester.pump(
      const Duration(seconds: 2),
    );

    // Pastikan halaman login atau proses inisialisasi tampil.
    expect(
      find.byType(LoginScreen).evaluate().isNotEmpty ||
          find.byType(CircularProgressIndicator).evaluate().isNotEmpty,
      isTrue,
    );
  });
}
