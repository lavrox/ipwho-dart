# ipwho: Dart client for the IPWho.org IP geolocation API

Look up an IPv4 or IPv6 address with the [IPWho.org](https://www.ipwho.org) IP geolocation API from Dart: location, timezone, currency, flag and network data (ASN, ISP, organisation) as typed objects. Works in Dart command-line apps, servers and Flutter apps on mobile and desktop.

Built and run by [Lavrox](https://lavrox.com).

## Get an API key

[Get a free key](https://www.ipwho.org/free-plan?utm_source=pub-dev&utm_medium=sdk): the free plan gives you 2,000 lookups a day and needs no credit card. Paid plans for more lookups are on the [IPWho.org pricing page](https://www.ipwho.org/pricing).

## Install

```sh
dart pub add ipwho
```

or, in a Flutter project, `flutter pub add ipwho`.

## Use it

```dart
import 'package:ipwho/ipwho.dart';

Future<void> main() async {
  final ipwho = IpWho('YOUR_API_KEY');

  final data = await ipwho.lookup('8.8.8.8'); // GET /ip/{ip}
  print(data.geoLocation?.country);           // United States
  print(data.geoLocation?.countryCode);       // US
  print(data.timezone?.timeZone);             // America/Chicago
  print(data.currency?.code);                 // USD
  print(data.connection?.asnNumber);          // 15169
  print(data.connection?.asnOrg);             // Google LLC

  ipwho.close();
}
```

### Other calls

```dart
// Only some parts of the reply (the API's `get` parameter):
final slim = await ipwho.lookup('8.8.8.8', fields: ['geoLocation', 'connection']);

// The address the request comes from (GET /me):
final mine = await ipwho.me();

// Many addresses in one request (GET /bulk/...).
// An address that cannot be looked up comes back as a row with success == false:
final rows = await ipwho.bulk(['8.8.8.8', '1.1.1.1', '10.0.0.1']);
for (final row in rows) {
  print(row.success ? row.data?.geoLocation?.country : row.message);
}
```

### Errors

`lookup` and `me` throw an `IpWhoException` (it has `message`, `statusCode` and, when the API sends one, `code`) for a reserved or malformed address, a rejected key, a reached limit, a timeout or a network failure:

```dart
try {
  await ipwho.lookup('10.0.0.1');
} on IpWhoException catch (e) {
  print(e); // IpWhoException: Reserved range/Invalid IP address (HTTP 404)
}
```

## Things to know

- Every field can be `null`: not every address has a country, region or city, and a `fields` filter leaves objects out.
- Field names are camelCase in Dart (`postalCode`, `flagIcon`, `asnNumber`). Each object also keeps the decoded reply in `raw`, with the API's own key spelling (`postal_Code`, `flag_Icon`, `asn_number`).
- The key is sent only in the `X-API-Key` header, to `https://api.ipwho.org`.
- A key inside an app can be read by anyone who has the app, so if that matters, call the API from your own server instead. In a Flutter web build the key is visible to every visitor in the same way.
- Each lookup counts against your plan's daily allowance.

## Links

- [IPWho.org](https://www.ipwho.org) and the [API reference](https://www.ipwho.org/docs/reference/single-ip-specific)
- [Source and issues](https://github.com/lavrox/ipwho-dart)

MIT licence.
