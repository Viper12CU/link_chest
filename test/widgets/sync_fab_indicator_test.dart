import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link_chest/services/sync/sync_service.dart';
import 'package:link_chest/widgets/molecules/sync_fab_indicator.dart';

void main() {
  final sync = SyncService.instance;

  setUp(() => sync.debugSetState(active: false, phase: SyncPhase.idle));
  tearDown(() => sync.debugSetState(active: false, phase: SyncPhase.idle));

  Future<void> pumpIndicator(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: SyncFabIndicator())),
      ),
    );
    await tester.pump();
  }

  double opacityOf(WidgetTester tester) {
    final opacity = tester.widget<Opacity>(
      find.descendant(
        of: find.byType(SyncFabIndicator),
        matching: find.byType(Opacity),
      ),
    );
    return opacity.opacity;
  }

  group('SyncFabIndicator', () {
    testWidgets('oculto y solo icono en idle', (tester) async {
      await pumpIndicator(tester);

      expect(opacityOf(tester), 0);
      expect(find.byIcon(Icons.sync_rounded), findsOneWidget);
    });

    testWidgets('aparece tras el retardo al sincronizar', (tester) async {
      await pumpIndicator(tester);
      expect(opacityOf(tester), 0);

      sync.debugSetState(active: true, phase: SyncPhase.syncing);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 240));

      expect(opacityOf(tester), greaterThan(0.9));

      // Limpieza: detener la animación continua.
      sync.debugSetState(active: false, phase: SyncPhase.idle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 240));
    });

    testWidgets('se oculta al terminar de sincronizar', (tester) async {
      sync.debugSetState(active: true, phase: SyncPhase.syncing);
      await pumpIndicator(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 240));
      expect(opacityOf(tester), greaterThan(0.9));

      sync.debugSetState(active: true, phase: SyncPhase.idle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 240));

      expect(opacityOf(tester), 0);
    });
  });
}
