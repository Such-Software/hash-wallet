import 'dart:io';

/// Moves a Wownero wallet cache out of the way so the wallet can be reopened.
///
/// The cache holds transaction keys and the polyseed, neither of which can be
/// rebuilt from the keys file. Nothing here deletes the original cache: it is
/// renamed next to the wallet, and [rollback] puts it back.
class WowneroCacheRecovery {
  WowneroCacheRecovery(this.path);

  /// Path of the wallet cache, without the `.keys` suffix.
  final String path;

  String? _originalAside;

  File get _cache => File(path);

  File get _backup {
    final separator = path.lastIndexOf(RegExp(r'[/\\]'));
    return File('${path.substring(0, separator + 1)}#_${path.substring(separator + 1)}');
  }

  bool get canRecover => File('$path.keys').existsSync();

  bool get hasBackup => _backup.existsSync();

  /// Replaces the cache with the backup made at an earlier save.
  void useBackup() {
    _clearCache();
    _backup.copySync(path);
  }

  /// Leaves no cache, so the wallet is rebuilt from its keys file.
  void useKeysOnly() => _clearCache();

  /// Restores the cache that was present before recovery began.
  void rollback() {
    final original = _originalAside;
    if (original == null) return;
    if (_cache.existsSync()) _cache.deleteSync();
    File(original).renameSync(path);
    _originalAside = null;
  }

  void _clearCache() {
    if (!_cache.existsSync()) return;
    if (_originalAside != null) {
      // Only a copy of the backup can be here; the original is already aside.
      _cache.deleteSync();
      return;
    }
    final aside = '$path.damaged-${DateTime.now().microsecondsSinceEpoch}';
    _cache.renameSync(aside);
    _originalAside = aside;
  }
}

/// Whether [error] means the cache could not be read. A wrong password or a
/// missing keys file must not touch the wallet's files.
bool isWowneroCacheError(Object error) {
  final message = error.toString();
  return const [
    'bad_alloc',
    'does not correspond',
    'basic_string',
    'input_stream',
    'input stream error',
    'invalid signature',
  ].any(message.contains);
}
