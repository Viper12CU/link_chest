import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String _jwt({required DateTime expiresAt}) {
  String encode(Map<String, dynamic> value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');

  final header = encode({'alg': 'none', 'typ': 'JWT'});
  final payload = encode({
    'sub': 'user-1',
    'exp': expiresAt.millisecondsSinceEpoch ~/ 1000,
  });
  return '$header.$payload.signature';
}

Session _session({required DateTime serverNow, DateTime? receivedAt}) {
  return Session(
    accessToken: _jwt(expiresAt: serverNow.add(const Duration(hours: 1))),
    expiresIn: 3600,
    refreshToken: 'refresh-token',
    tokenType: 'bearer',
    receivedAt: receivedAt,
    user: User(id: 'user-1', audience: 'authenticated', createdAt: serverNow),
  );
}

void main() {
  const expiraEnUnaHora = Duration(hours: 1);

  group('Session con reloj del dispositivo desfasado', () {
    test('una hora adelantado no invalida una sesión recién recibida', () {
      final serverNow = DateTime.utc(2026, 1, 1, 12);
      final deviceNow = serverNow.add(expiraEnUnaHora);
      final session = _session(serverNow: serverNow, receivedAt: deviceNow);

      withClock(Clock.fixed(deviceNow), () {
        expect(session.isExpired, isFalse);
      });
    });

    test('una hora atrasado tampoco invalida una sesión recién recibida', () {
      final serverNow = DateTime.utc(2026, 1, 1, 12);
      final deviceNow = serverNow.subtract(expiraEnUnaHora);
      final session = _session(serverNow: serverNow, receivedAt: deviceNow);

      withClock(Clock.fixed(deviceNow), () {
        expect(session.isExpired, isFalse);
      });
    });

    test('expira cuando transcurre expiresIn desde la recepción', () {
      final serverNow = DateTime.utc(2026, 1, 1, 12);
      final deviceNow = serverNow.add(expiraEnUnaHora);
      final session = _session(serverNow: serverNow, receivedAt: deviceNow);

      withClock(
        Clock.fixed(
          deviceNow.add(expiraEnUnaHora).add(const Duration(minutes: 1)),
        ),
        () {
          expect(session.isExpired, isTrue);
        },
      );
    });

    test('sin receivedAt conserva el comportamiento del claim exp', () {
      final serverNow = DateTime.utc(2026, 1, 1, 12);
      final deviceNow = serverNow.add(expiraEnUnaHora);
      final session = _session(serverNow: serverNow);

      withClock(Clock.fixed(deviceNow), () {
        expect(session.isExpired, isTrue);
      });
    });
  });
}
