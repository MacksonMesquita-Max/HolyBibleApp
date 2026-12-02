import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:verbum/app/app.dart';
import 'package:verbum/features/authentication_screen/data/datasources/shared_preferences_local_session_data_source.dart';

void main() {
  testWidgets('restaura o usuário na Home após a splash', (tester) async {
    final store = InMemorySharedPreferencesAsync.empty();
    SharedPreferencesAsyncPlatform.instance = store;
    final sessionDataSource = SharedPreferencesLocalSessionDataSource(
      preferences: SharedPreferencesAsync(),
    );
    await sessionDataSource.saveFullName('Ana Silva');

    await tester.pumpWidget(const VerbumApp());
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Bom dia, Ana.'), findsOneWidget);
  });
}
