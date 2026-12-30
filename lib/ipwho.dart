/// Dart client for the IPWho.org IP geolocation API.
///
/// ```dart
/// final ipwho = IpWho(apiKey);
/// final data = await ipwho.lookup('8.8.8.8');
/// print(data.geoLocation?.country);
/// ipwho.close();
/// ```
library;

export 'src/client.dart' show IpWho;
export 'src/exceptions.dart' show IpWhoException;
export 'src/models.dart';
