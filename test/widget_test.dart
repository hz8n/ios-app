import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:robot_it/app.dart';
import 'package:robot_it/state/app_store.dart';

void main() {
  testWidgets('splash shows the ROBOT IT brand and developer credit', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final store = AppStore(prefs);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppStore>.value(
        value: store,
        child: const RobotItApp(),
      ),
    );
    await tester.pump();

    expect(find.text('ROBOT IT'), findsWidgets);
    expect(find.textContaining('Al3rab'), findsOneWidget);
    expect(store.language.name, 'ar');

    await tester.pump(const Duration(seconds: 3));
  });
}
