// One real lookup against api.ipwho.org. Pass the path of a file holding the key
// in IPWHO_API_KEY_FILE; the key itself is never printed.
import 'dart:io';

import 'package:ipwho/ipwho.dart';

Future<void> main() async {
  final file = Platform.environment['IPWHO_API_KEY_FILE'];
  if (file == null) {
    stderr.writeln('Set IPWHO_API_KEY_FILE to a file that holds the key.');
    exit(2);
  }
  final ipwho = IpWho(File(file).readAsStringSync().trim());
  for (final ip in ['8.8.8.8', '1.1.1.1', '2606:4700:4700::1111']) {
    final d = await ipwho.lookup(ip);
    print(
        '$ip country=${d.geoLocation?.country} asn=${d.connection?.asnNumber}');
  }
  try {
    await ipwho.lookup('10.0.0.1');
  } on IpWhoException catch (e) {
    print('10.0.0.1 -> $e');
  }
  final rows = await ipwho.bulk(['8.8.8.8', '10.0.0.1']);
  print('bulk: ${rows.map((r) => r.success).toList()}');
  ipwho.close();
}
