import 'dart:ffi';
import 'dart:io';

import 'package:sqlite3/open.dart' as sqlite3_open;

bool _ready = false;

/// Prepares the sqlite3 loader for Drift VM tests on a Windows host.
///
/// drift 2.19.1 pins sqlite3 2.4.5 (newer versions need web ^1.0.0,
/// incompatible with the frozen Firebase constraints), and that version
/// does not bundle a Windows library. On Windows the test host loads
/// the OS-provided winsqlite3.dll instead; the app itself uses
/// sqlite3_flutter_libs on mobile. Must run before any database opens.
void ensureTestSqlite() {
  if (_ready) {
    return;
  }
  _ready = true;
  if (Platform.isWindows) {
    sqlite3_open.open.overrideForAll(
      () => DynamicLibrary.open('winsqlite3.dll'),
    );
  }
}
