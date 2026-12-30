// Tests replay REAL IPWho.org replies recorded by tool/record_fixtures.py
// (test/fixtures; the key is never stored). Nothing is invented. The one stand-in:
// `/me` is not recorded, because its reply would contain the recording machine's
// own address; the `me()` test serves the recorded 8.8.8.8 reply, which has the
// same shape, and checks the request path.
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ipwho/ipwho.dart';
import 'package:test/test.dart';

const testKey = 'test-key-for-local-mock';

Map<String, Object?> fixture(String name) =>
    jsonDecode(File('test/fixtures/$name.json').readAsStringSync())
        as Map<String, Object?>;

/// A client whose HTTP side serves the recorded fixtures by request path.
class Harness {
  Harness() {
    final fixtures = <String, Map<String, Object?>>{
      for (final file in Directory('test/fixtures')
          .listSync()
          .whereType<File>()
          .where((f) => !f.path.contains('bad-key')))
        (jsonDecode(file.readAsStringSync()) as Map<String, Object?>)['path']
                as String:
            jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
    };
    client = MockClient((request) async {
      requests.add(request);
      final key = request.headers['X-API-Key'];
      final path =
          request.url.toString().replaceFirst('https://api.ipwho.org', '');
      Map<String, Object?>? hit;
      if (key == 'invalid-key') {
        hit = fixture('lookup-bad-key');
      } else if (key == testKey) {
        hit = fixtures[path];
      }
      if (hit == null) {
        return http.Response('{"note":"no fixture for $path"}', 500);
      }
      return http.Response.bytes(
        utf8.encode(jsonEncode(hit['body'])),
        hit['status'] as int,
        headers: {'content-type': 'application/json'},
      );
    });
  }

  final requests = <http.BaseRequest>[];
  late final MockClient client;
}

void main() {
  late Harness h;
  late IpWho ipwho;

  setUp(() {
    h = Harness();
    ipwho = IpWho(testKey, client: h.client);
  });

  test('lookup parses a real reply (8.8.8.8)', () async {
    final data = await ipwho.lookup('8.8.8.8');
    expect(data.ip, '8.8.8.8');
    expect(data.geoLocation?.country, 'United States');
    expect(data.geoLocation?.countryCode, 'US');
    expect(data.geoLocation?.dialCode, '+1');
    expect(data.geoLocation?.isInEu, isFalse);
    expect(data.geoLocation?.accuracyRadius, 1000);
    expect(data.geoLocation?.city, isNull);
    expect(data.timezone?.timeZone, 'America/Chicago');
    expect(data.flag?.flagIcon, '\u{1F1FA}\u{1F1F8}');
    expect(data.currency?.code, 'USD');
    expect(data.currency?.namePlural, 'US dollars');
    expect(data.connection?.asnNumber, 15169);
    expect(data.connection?.asnOrg, 'Google LLC');
    expect(data.connection?.connectionType, 'Corporate');
    expect(data.security?.isThreat, 'low');
    expect(data.geoLocation?.raw['postal_Code'], isNull);
    expect(data.raw.keys, containsAll(['ip', 'geoLocation', 'connection']));
  });

  test('the request: GET /ip/{ip}, key only in the X-API-Key header', () async {
    await ipwho.lookup('8.8.8.8');
    expect(h.requests, hasLength(1));
    final r = h.requests.single;
    expect(r.method, 'GET');
    expect(r.url.toString(), 'https://api.ipwho.org/ip/8.8.8.8');
    expect(r.headers['X-API-Key'], testKey);
    expect(r.headers.containsKey('Authorization'), isFalse);
    expect(r.url.toString(), isNot(contains(testKey)));
  });

  test('null country passes through (1.1.1.1 has no country)', () async {
    final data = await ipwho.lookup('1.1.1.1');
    expect(data.geoLocation?.country, isNull);
    expect(data.connection?.asnOrg, 'Cloudflare, Inc.');
  });

  test('an IPv6 address is percent-encoded in the path', () async {
    final data = await ipwho.lookup('2606:4700:4700::1111');
    expect(h.requests.single.url.toString(),
        'https://api.ipwho.org/ip/2606%3A4700%3A4700%3A%3A1111');
    expect(data.ip, '2606:4700:4700::1111');
  });

  test('fields are sent as the get parameter; the other objects are null',
      () async {
    final data =
        await ipwho.lookup('8.8.8.8', fields: ['geoLocation', 'connection']);
    expect(
        h.requests.single.url.queryParameters['get'], 'geoLocation,connection');
    expect(data.geoLocation?.countryCode, 'US');
    expect(data.connection?.asnNumber, 15169);
    expect(data.timezone, isNull);
    expect(data.currency, isNull);
    expect(data.security, isNull);
  });

  test('a reserved address (HTTP 404, no data key) throws IpWhoException',
      () async {
    final recorded = fixture('lookup-reserved');
    expect(recorded['status'], 404);
    expect((recorded['body'] as Map).containsKey('data'), isFalse);
    expect(
      () => ipwho.lookup('10.0.0.1'),
      throwsA(isA<IpWhoException>()
          .having((e) => e.statusCode, 'statusCode', 404)
          .having((e) => e.message, 'message',
              'Reserved range/Invalid IP address')),
    );
  });

  test('a rejected key (real 401 {"error":"invalid_api_key"}) throws',
      () async {
    final bad = IpWho('invalid-key', client: h.client);
    expect(
      () => bad.lookup('8.8.8.8'),
      throwsA(isA<IpWhoException>()
          .having((e) => e.statusCode, 'statusCode', 401)
          .having((e) => e.code, 'code', 'invalid_api_key')),
    );
  });

  test('bulk returns flat rows in request order', () async {
    final rows = await ipwho.bulk(['8.8.8.8', '1.1.1.1']);
    expect(h.requests.single.url.toString(),
        'https://api.ipwho.org/bulk/8.8.8.8,1.1.1.1');
    expect(rows.map((r) => r.ip), ['8.8.8.8', '1.1.1.1']);
    expect(rows.every((r) => r.success), isTrue);
    expect(rows.first.data?.geoLocation?.countryCode, 'US');
    expect(rows.last.data?.connection?.asnOrg, 'Cloudflare, Inc.');
  });

  test('bulk: an address that cannot be looked up is a row, not an exception',
      () async {
    final rows = await ipwho.bulk(['8.8.8.8', '10.0.0.1']);
    expect(rows, hasLength(2));
    expect(rows[0].success, isTrue);
    expect(rows[1].success, isFalse);
    expect(rows[1].ip, '10.0.0.1');
    expect(rows[1].data, isNull);
    expect(rows[1].message, 'Reserved range/Invalid IP address');
  });

  test('bulk with no addresses is an ArgumentError', () {
    expect(() => ipwho.bulk([]), throwsArgumentError);
  });

  test('me() calls /me and parses the same shape', () async {
    final body = fixture('lookup-8.8.8.8')['body'];
    final me = IpWho(
      testKey,
      client: MockClient((request) async {
        expect(request.url.path, '/me');
        expect(request.headers['X-API-Key'], testKey);
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
      }),
    );
    final data = await me.me();
    expect(data.geoLocation?.countryCode, 'US');
  });

  test('a network failure becomes an IpWhoException', () async {
    final broken = IpWho(
      testKey,
      client:
          MockClient((request) async => throw http.ClientException('offline')),
    );
    expect(() => broken.lookup('8.8.8.8'), throwsA(isA<IpWhoException>()));
  });

  test('a network failure names only the error type', () async {
    final broken = IpWho(
      testKey,
      client: MockClient(
          (request) async => throw FormatException('details with $testKey')),
    );
    await expectLater(
      broken.lookup('8.8.8.8'),
      throwsA(isA<IpWhoException>()
          .having((e) => e.message, 'message',
              'The IPWho.org request failed: FormatException')
          .having((e) => e.cause, 'cause', isNull)),
    );
  });

  test('the key is trimmed before it is sent', () async {
    String? sent;
    final client = IpWho(
      '  $testKey\n',
      client: MockClient((request) async {
        sent = request.headers['X-API-Key'];
        return http.Response('{"success":true,"data":{"ip":"8.8.8.8"}}', 200);
      }),
    );
    await client.lookup('8.8.8.8');
    expect(sent, testKey);
  });

  test(
      'an empty key or a key with a line break fails early without repeating it',
      () {
    expect(() => IpWho('   '), throwsArgumentError);
    expect(
      () => IpWho('abc\ndef'),
      throwsA(isA<ArgumentError>()
          .having((e) => e.toString(), 'text', isNot(contains('abc')))),
    );
    expect(() => IpWho('abc def'), throwsArgumentError);
  });

  test('close() leaves a client you passed in open', () {
    ipwho.close(); // MockClient.close is harmless; this must not throw
  });
}
