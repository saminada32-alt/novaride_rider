import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:novaride_rider/core/utils/jwt_utils.dart';

String _jwt(Map<String, dynamic> payload) {
  String enc(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${enc({'alg': 'HS256'})}.${enc(payload)}.signature';
}

void main() {
  test('reads the expiry of a token', () {
    final exp = DateTime.now().add(const Duration(hours: 5));
    final got = JwtUtils.expiry(_jwt({'sub': 1, 'exp': exp.millisecondsSinceEpoch ~/ 1000}));

    expect(got, isNotNull);
    expect(got!.difference(exp).inSeconds.abs(), lessThan(2));
  });

  test('returns null instead of throwing for anything that is not a usable token', () {
    expect(JwtUtils.expiry(null), isNull);
    expect(JwtUtils.expiry(''), isNull);
    expect(JwtUtils.expiry('not-a-jwt'), isNull);
    expect(JwtUtils.expiry('a.!!!.c'), isNull);
    expect(JwtUtils.expiry(_jwt({'sub': 1})), isNull);
    expect(JwtUtils.expiry(_jwt({'exp': 'soon'})), isNull);
  });

  test('knows an old token is expired', () {
    final past = DateTime.now().subtract(const Duration(days: 1));
    final got = JwtUtils.expiry(_jwt({'exp': past.millisecondsSinceEpoch ~/ 1000}));
    expect(got!.isBefore(DateTime.now()), isTrue);
  });
}
