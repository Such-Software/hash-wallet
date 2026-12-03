import 'dart:io';

import 'package:cw_wownero/wownero_cache_recovery.dart';
// Compiles the native open path, which the root analyzer does not check.
// ignore: unused_import
import 'package:cw_wownero/wownero_wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  late File cache;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('wow_recovery');
    cache = File('${dir.path}/bag')..writeAsStringSync('original');
    File('${dir.path}/bag.keys').writeAsStringSync('keys');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  List<String> contents() =>
      dir.listSync().whereType<File>().map((f) => f.readAsStringSync()).toList();

  test('the original cache survives every step and can be put back', () {
    File('${dir.path}/#_bag').writeAsStringSync('backup');
    final recovery = WowneroCacheRecovery(cache.path);

    recovery.useBackup();
    expect(cache.readAsStringSync(), 'backup');
    expect(contents(), contains('original'));

    recovery.useKeysOnly();
    expect(cache.existsSync(), isFalse);
    expect(contents(), containsAll(['original', 'backup', 'keys']));

    recovery.rollback();
    expect(cache.readAsStringSync(), 'original');
  });

  test('rollback replaces a cache that a failed attempt left behind', () {
    final recovery = WowneroCacheRecovery(cache.path)..useKeysOnly();
    cache.writeAsStringSync('partial rebuild');
    recovery.rollback();
    expect(cache.readAsStringSync(), 'original');
  });

  test('a wallet without its keys file is not recoverable', () {
    File('${dir.path}/bag.keys').deleteSync();
    expect(WowneroCacheRecovery(cache.path).canRecover, isFalse);
  });

  test('a wrong password never counts as a damaged cache', () {
    expect(isWowneroCacheError(Exception('invalid password')), isFalse);
    expect(isWowneroCacheError(Exception('std::bad_alloc')), isTrue);
  });
}
