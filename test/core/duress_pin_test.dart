import 'package:flutter_test/flutter_test.dart';
import 'package:hash_wallet/core/auth_service.dart';
import 'package:hash_wallet/core/reset_service.dart';
import 'package:hash_wallet/core/secure_storage.dart';
import 'package:hash_wallet/entities/encrypt.dart';
import 'package:hash_wallet/entities/preferences_key.dart';
import 'package:hash_wallet/entities/secret_store_key.dart';
import 'package:hash_wallet/store/app_store.dart';
import 'package:hash_wallet/store/authentication_store.dart';
import 'package:hash_wallet/store/settings_store.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Storage extends Mock implements SecureStorage {}

class _Settings extends Mock implements SettingsStore {}

class _AppStore extends Mock implements AppStore {}

class _Reset extends Mock implements ResetService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final duressKey = generateStoreKeyFor(key: SecretStoreKey.duressPinCodePassword);

  test('a leftover duress PIN does nothing while the feature is off', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = _Storage();
    final settings = _Settings();
    final reset = _Reset();
    when(() => settings.enableDuressPin).thenReturn(false);
    when(() => storage.read(key: generateStoreKeyFor(key: SecretStoreKey.pinCodePassword)))
        .thenAnswer((_) async => encodedPinCode(pin: '1234'));
    when(() => storage.read(key: duressKey)).thenAnswer((_) async => encodedPinCode(pin: '9999'));

    final auth = AuthService(
      secureStorage: storage,
      sharedPreferences: await SharedPreferences.getInstance(),
      settingsStore: settings,
      authenticationStore: AuthenticationStore(),
      appStore: _AppStore(),
      resetService: reset,
      walletList: [],
    );

    expect(await auth.authenticate('9999'), isFalse);
    expect(await auth.authenticate('1234'), isTrue);
    verifyNever(() => storage.deleteAll());
  });

  test('a new install clears the duress PIN left in the Keychain', () async {
    SharedPreferences.setMockInitialValues({PreferencesKey.isNewInstall: true});
    final storage = _Storage();
    when(() => storage.readAll()).thenAnswer((_) async => {duressKey: 'x'});
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((_) async {});

    await ResetService(
      secureStorage: storage,
      authenticationStore: AuthenticationStore(),
      settingsStore: _Settings(),
    ).resetAuthDataOnNewInstall(await SharedPreferences.getInstance());

    verify(() => storage.delete(key: duressKey)).called(1);
    verify(() => storage.delete(key: SecureKey.enableDuressPin)).called(1);
  });
}
