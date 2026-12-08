import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:robot_it/app.dart';
import 'package:robot_it/state/app_store.dart';

void main() {
  testWidgets('main tabs render without layout exceptions', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final store = AppStore(prefs);

    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppStore>.value(
        value: store,
        child: const RobotItApp(),
      ),
    );

    // Splash → shell (2.3s timer + 520ms fade).
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('ROBOT IT'), findsWidgets);
    expect(tester.takeException(), isNull);

    for (final tab in ['استكشف', 'المسابقات', 'الطلبات', 'حسابي', 'الرئيسية']) {
      await tester.tap(find.text(tab).last);
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pump(const Duration(milliseconds: 450));
      expect(
        tester.takeException(),
        isNull,
        reason: 'tab "$tab" should render cleanly',
      );
    }
  });
}
