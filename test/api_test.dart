import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rentiq/core/api.dart';

void main() {
  Api api(int status, String body) =>
      Api(baseUrl: 'http://test', client: MockClient((_) async => http.Response.bytes(utf8.encode(body), status)));
  Matcher fails(String code) => throwsA(isA<ApiFailure>().having((f) => f.code, 'code', code));

  test('reads accents and empty answers', () async {
    expect(await api(200, '{"name":"Kivu Mobilité"}').get('/x'), {'name': 'Kivu Mobilité'});
    expect(await api(200, '').post('/x'), isNull);
  });

  test('passes on backend codes and survives non-JSON errors', () async {
    await expectLater(api(409, '{"code":"DATES_TAKEN"}').post('/x'), fails('DATES_TAKEN'));
    await expectLater(api(502, '<html>').get('/x'), fails('UNKNOWN'));
  });

  test('reports a lost connection', () async {
    final offline = Api(baseUrl: 'http://test', client: MockClient((_) async => throw http.ClientException('down')));
    await expectLater(offline.get('/x'), fails('NETWORK'));
  });

  test('ends the session only when a sent token is refused', () async {
    var expired = 0;
    final refused = api(401, '{"code":"BAD_CREDENTIALS"}')..onSessionExpired = () => expired++;
    await expectLater(refused.post('/auth/login'), fails('BAD_CREDENTIALS'));
    refused.token = 'old';
    await expectLater(refused.get('/cars', public: true), fails('BAD_CREDENTIALS'));
    expect(expired, 0);
    await expectLater(refused.get('/me'), fails('SESSION_EXPIRED'));
    expect(expired, 1);
  });
}
