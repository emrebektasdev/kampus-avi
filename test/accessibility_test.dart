import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_avi/content.dart';
import 'package:kampus_avi/main.dart';
import 'package:kampus_avi/storage.dart';
import 'package:kampus_avi/game.dart';
import 'package:kampus_avi/screens.dart';
import 'start_test.dart' show MemoryGames;

void main() {
  testWidgets('Büyük yazıda rota seçimi ve öneri erişilebilir', (tester) async {
    tester.view.physicalSize = const Size(320, 680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = 1.65;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final s = campus();
    final game = Run.fresh(
      s,
    ).scan('KA1-T1').answer('T1', 'Kütüphane ve Laboratuvar');
    final vm = GameViewModel(MemoryGames(), s, [game]);
    await tester.pumpWidget(MainApp(model: vm));
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.textContaining('Devam et'));
    expect(find.text('Öneri · Laboratuvar'), findsOneWidget);
    await tap(find.text('Kolay bulmaca'));
    expect(find.text('Öneri · Kütüphane'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(vm.current!.total, 100);
  });

  testWidgets('Boş ve hatalı kartlarda kullanıcı giriş ekranında kalır', (
    tester,
  ) async {
    final scenario = campus();
    final vm = GameViewModel(MemoryGames(), scenario, [Run.fresh(scenario)]);
    await tester.pumpWidget(
      MaterialApp(home: StationEntry(camera: false, activate: vm.scan)),
    );
    await tester.tap(find.text('İstasyona git'));
    await tester.pumpAndSettle();
    expect(find.text('Karttaki kodu yaz.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'abcd');
    await tester.tap(find.text('İstasyona git'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kod biçimi'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('Yardım penceresi puan kesintilerini açıklar', (tester) async {
    await tester.pumpWidget(
      MainApp(model: GameViewModel(MemoryGames(), campus(), [])),
    );
    await tester.tap(find.byTooltip('Nasıl oynanır?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('10 puan'), findsWidgets);
    expect(find.textContaining('5 puan'), findsWidgets);
  });
}
