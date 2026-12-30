import 'dart:io';

import 'package:ipwho/ipwho.dart';

/// Looks up an address with your IPWho.org key.
///
/// Run: IPWHO_API_KEY=... dart run example/example.dart 8.8.8.8
Future<void> main(List<String> args) async {
  final key = Platform.environment['IPWHO_API_KEY'];
  if (key == null || key.isEmpty) {
    stderr.writeln(
        'Set IPWHO_API_KEY. A free key: https://www.ipwho.org/free-plan');
    exit(64);
  }
  final ipwho = IpWho(key);
  try {
    final data = await ipwho.lookup(args.isEmpty ? '8.8.8.8' : args.first);
    print('${data.ip}: ${data.geoLocation?.country ?? 'no country'}, '
        'AS${data.connection?.asnNumber} ${data.connection?.asnOrg}');
  } on IpWhoException catch (error) {
    stderr.writeln(error);
    exitCode = 1;
  } finally {
    ipwho.close();
  }
}
