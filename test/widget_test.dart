import 'package:flutter_test/flutter_test.dart';
import 'package:almova_mobile/data/repositories/almova_repository.dart';
import 'package:almova_mobile/main.dart';
import 'package:almova_mobile/ui/features/shell/view_models/almova_view_model.dart';

void main() {
  testWidgets(
      'ALMOVA starts directly on Login page, supports Register page, and separates Customer vs Driver Dashboards',
      (WidgetTester tester) async {
    final repository = AlmovaRepository();
    final viewModel = AlmovaViewModel(repository: repository);

    await tester.pumpWidget(AlmovaApp(viewModel: viewModel));
    await tester.pumpAndSettle();

    // 1. Verifikasi langsung di halaman Login ("Selamat Datang") tanpa Split Screen
    expect(find.text('ALMOVA'), findsWidgets);
    expect(find.text('Ride Beyond.'), findsOneWidget);
    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    // 2. Masuk ke Dashboard Customer
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih Layanan ALMOVA'), findsOneWidget);

    // 3. Beralih ke Dashboard Driver melalui tab Profil
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ke Akun Driver'));
    await tester.pumpAndSettle();

    expect(find.text('Siap Terima Order'), findsOneWidget);
  });
}
