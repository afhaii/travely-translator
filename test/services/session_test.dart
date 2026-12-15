import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travely/app/data/services/token_storage.dart';
import 'package:travely/app/data/services/auth_service.dart';
import 'package:travely/app/data/models/user_model.dart';

void main() {
  const user = UserModel(id: 9, name: 'Demo', email: 'demo@example.org');
  late TokenStorage store;
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'travely_auth_token': 'old',
      'travely_auth_user': 'old',
    });
    FlutterSecureStorage.setMockInitialValues({});
    store = TokenStorage();
  });
  test('Legacy values removed, session restored and cleared', () async {
    expect(await store.readToken(), isNull);
    await store.saveSession(token: 'sample', user: user);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    expect(await TokenStorage().readToken(), 'sample');
    expect((await store.readUser())?.id, 9);
    await store.clear();
    expect(await store.readToken(), isNull);
    expect(await store.readUser(), isNull);
  });
  for (final status in [401, 503]) {
    test('Profile cannot authorize access on HTTP $status', () async {
      await store.saveSession(token: 'sample', user: user);
      final api = ApiAuthService(
        tokenStorage: store,
        client: MockClient((_) async => http.Response('{}', status)),
      );
      expect(await api.getCurrentUser(), isNull);
      expect(await store.readToken(), status == 401 ? isNull : 'sample');
    });
  }
}
