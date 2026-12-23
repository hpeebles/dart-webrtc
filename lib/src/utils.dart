import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math';

import 'package:web/web.dart' as web;

bool get isMobile {
  final toMatch = [
    'Android',
    'webOS',
    'iPhone',
    'iPad',
    'iPod',
    'BlackBerry',
    'Windows Phone',
    'OpenHarmony'
  ];
  return toMatch.indexWhere((device) => web.window.navigator.userAgent
          .contains(RegExp(device, caseSensitive: false))) !=
      -1;
}

String randomString(int length) {
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final rnd = Random();
  final buf = StringBuffer();
  for (var i = 0; i < length; i++) {
    buf.write(chars[rnd.nextInt(chars.length)]);
  }
  return buf.toString();
}

final _secureRandom = Random.secure();

String generateUuidV4() {
  final bytes = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  String hex(int start, int end) => bytes
      .getRange(start, end)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
}

/// The id kept on [object] under [key], made on first use, so every Dart
/// object for one JS object reports the same id and no two JS objects share
/// one. Not its `hashCode`: that is 0 for every JS object under dart2wasm, and
/// under dart2js for any class the program has no native type for.
String idKeptOn(JSObject object, JSString key) {
  final id = object.getProperty<JSString?>(key);
  if (id != null) return id.toDart;
  final newId = generateUuidV4();
  object.setProperty(key, newId.toJS);
  return newId;
}
