// Typed views of the IPWho.org reply. Every field can be null: not every address
// has a country, region or city, and a `fields` filter leaves objects out.
// Wire keys keep the API's own spelling (postal_Code, flag_Icon, asn_number ...);
// Dart names are camelCase. Each object keeps its decoded JSON in [raw] so a field
// the API adds later is never lost.

/// Reads [value] as a string, or null.
String? _string(Object? value) => value is String ? value : null;

/// Reads [value] as a number, or null.
num? _num(Object? value) => value is num ? value : null;

/// Reads [value] as an int, or null (whole-valued numbers such as 15169.0 count).
int? _int(Object? value) => value is num ? value.toInt() : null;

/// Reads [value] as a bool, or null.
bool? _bool(Object? value) => value is bool ? value : null;

/// Reads [value] as a JSON object, or null.
Map<String, Object?>? _map(Object? value) =>
    value is Map ? value.cast<String, Object?>() : null;

/// Builds a model from a nested JSON object, or null when it is absent.
T? _nested<T>(Object? value, T Function(Map<String, Object?>) build) {
  final map = _map(value);
  return map == null ? null : build(map);
}

/// Where the address is: continent, country, region, city, coordinates and postal code.
class GeoLocation {
  /// Creates a [GeoLocation] from a decoded JSON object.
  GeoLocation.fromJson(Map<String, Object?> json)
      : raw = json,
        continent = _string(json['continent']),
        continentCode = _string(json['continentCode']),
        country = _string(json['country']),
        countryCode = _string(json['countryCode']),
        capital = _string(json['capital']),
        region = _string(json['region']),
        regionCode = _string(json['regionCode']),
        city = _string(json['city']),
        postalCode = _string(json['postal_Code']),
        dialCode = _string(json['dial_code']),
        isInEu = _bool(json['is_in_eu']),
        latitude = _num(json['latitude']),
        longitude = _num(json['longitude']),
        accuracyRadius = _num(json['accuracy_radius']);

  /// The decoded JSON this object was built from.
  final Map<String, Object?> raw;

  /// Continent name.
  final String? continent;

  /// Continent code.
  final String? continentCode;

  /// Country name; null for addresses with no known country.
  final String? country;

  /// Country code.
  final String? countryCode;

  /// Capital city of the country.
  final String? capital;

  /// Region (state, province); often null.
  final String? region;

  /// Region code.
  final String? regionCode;

  /// City; often null.
  final String? city;

  /// Postal code (wire key `postal_Code`).
  final String? postalCode;

  /// International dial code (wire key `dial_code`).
  final String? dialCode;

  /// Whether the country is in the European Union (wire key `is_in_eu`).
  final bool? isInEu;

  /// Latitude.
  final num? latitude;

  /// Longitude.
  final num? longitude;

  /// Accuracy radius in kilometres (wire key `accuracy_radius`).
  final num? accuracyRadius;
}

/// Time zone of the location.
class Timezone {
  /// Creates a [Timezone] from a decoded JSON object.
  Timezone.fromJson(Map<String, Object?> json)
      : raw = json,
        timeZone = _string(json['time_zone']),
        abbr = _string(json['abbr']),
        offset = _num(json['offset']),
        isDst = _bool(json['is_dst']),
        utc = _string(json['utc']),
        currentTime = _string(json['current_time']);

  /// The decoded JSON this object was built from.
  final Map<String, Object?> raw;

  /// IANA time zone name, for example `America/Chicago` (wire key `time_zone`).
  final String? timeZone;

  /// Abbreviation, for example `CST`.
  final String? abbr;

  /// UTC offset in seconds.
  final num? offset;

  /// Whether daylight saving time is in effect (wire key `is_dst`).
  final bool? isDst;

  /// UTC offset as text, for example `-06:00`.
  final String? utc;

  /// Current local time as an ISO 8601 string (wire key `current_time`).
  final String? currentTime;
}

/// The country's flag.
class Flag {
  /// Creates a [Flag] from a decoded JSON object.
  Flag.fromJson(Map<String, Object?> json)
      : raw = json,
        flagIcon = _string(json['flag_Icon']),
        flagUnicode = _string(json['flag_unicode']);

  /// The decoded JSON this object was built from.
  final Map<String, Object?> raw;

  /// The flag emoji (wire key `flag_Icon`).
  final String? flagIcon;

  /// The flag's Unicode code points (wire key `flag_unicode`).
  final String? flagUnicode;
}

/// The country's currency.
class Currency {
  /// Creates a [Currency] from a decoded JSON object.
  Currency.fromJson(Map<String, Object?> json)
      : raw = json,
        code = _string(json['code']),
        symbol = _string(json['symbol']),
        name = _string(json['name']),
        namePlural = _string(json['name_plural']);

  /// The decoded JSON this object was built from.
  final Map<String, Object?> raw;

  /// Currency code, for example `USD`.
  final String? code;

  /// Currency symbol.
  final String? symbol;

  /// Currency name.
  final String? name;

  /// Plural currency name (wire key `name_plural`).
  final String? namePlural;
}

/// The network the address belongs to.
class Connection {
  /// Creates a [Connection] from a decoded JSON object.
  Connection.fromJson(Map<String, Object?> json)
      : raw = json,
        asnNumber = _int(json['asn_number']),
        asnOrg = _string(json['asn_org']),
        isp = _string(json['isp']),
        org = _string(json['org']),
        domain = _string(json['domain']),
        connectionType = _string(json['connection_type']);

  /// The decoded JSON this object was built from.
  final Map<String, Object?> raw;

  /// Autonomous system number (wire key `asn_number`).
  final int? asnNumber;

  /// Autonomous system organisation (wire key `asn_org`).
  final String? asnOrg;

  /// Internet service provider.
  final String? isp;

  /// Organisation.
  final String? org;

  /// Domain of the network.
  final String? domain;

  /// One of `Cable/DSL`, `Cellular`, `Corporate`, `Satellite`, or null
  /// (wire key `connection_type`). `Corporate` also covers offices, VPNs and
  /// cloud networks.
  final String? connectionType;
}

/// Basic signals the API returns with every full reply.
class Security {
  /// Creates a [Security] from a decoded JSON object.
  Security.fromJson(Map<String, Object?> json)
      : raw = json,
        isVpn = _bool(json['isVpn']),
        isTor = _bool(json['isTor']),
        isThreat = _string(json['isThreat']);

  /// The decoded JSON this object was built from.
  final Map<String, Object?> raw;

  /// VPN flag (wire key `isVpn`).
  final bool? isVpn;

  /// Tor exit node flag (wire key `isTor`).
  final bool? isTor;

  /// Coarse level as a string, for example `low` (wire key `isThreat`).
  final String? isThreat;
}

/// A name with a version, as in the parsed user agent.
class NameVersion {
  /// Creates a [NameVersion] from a decoded JSON object.
  NameVersion.fromJson(Map<String, Object?> json)
      : raw = json,
        name = _string(json['name']),
        version = _string(json['version']);

  /// The decoded JSON this object was built from.
  final Map<String, Object?> raw;

  /// Name.
  final String? name;

  /// Version, or `Unknown`.
  final String? version;
}

/// The request's user agent, parsed by the API.
class UserAgent {
  /// Creates a [UserAgent] from a decoded JSON object.
  UserAgent.fromJson(Map<String, Object?> json)
      : raw = json,
        browser = _nested(json['browser'], NameVersion.fromJson),
        engine = _nested(json['engine'], NameVersion.fromJson),
        os = _nested(json['os'], NameVersion.fromJson),
        deviceType = _string(_map(json['device'])?['type']),
        deviceVendor = _string(_map(json['device'])?['vendor']),
        deviceModel = _string(_map(json['device'])?['model']),
        cpuArchitecture = _string(_map(json['cpu'])?['architecture']);

  /// The decoded JSON this object was built from.
  final Map<String, Object?> raw;

  /// Browser.
  final NameVersion? browser;

  /// Rendering engine.
  final NameVersion? engine;

  /// Operating system.
  final NameVersion? os;

  /// Device type (from `device.type`).
  final String? deviceType;

  /// Device vendor (from `device.vendor`).
  final String? deviceVendor;

  /// Device model (from `device.model`).
  final String? deviceModel;

  /// CPU architecture (from `cpu.architecture`).
  final String? cpuArchitecture;
}

/// The `data` object of a lookup reply.
class IpData {
  /// Creates an [IpData] from a decoded JSON object.
  IpData.fromJson(Map<String, Object?> json)
      : raw = json,
        ip = _string(json['ip']),
        geoLocation = _nested(json['geoLocation'], GeoLocation.fromJson),
        timezone = _nested(json['timezone'], Timezone.fromJson),
        flag = _nested(json['flag'], Flag.fromJson),
        currency = _nested(json['currency'], Currency.fromJson),
        connection = _nested(json['connection'], Connection.fromJson),
        security = _nested(json['security'], Security.fromJson),
        userAgent = _nested(json['userAgent'], UserAgent.fromJson);

  /// The decoded JSON this object was built from.
  final Map<String, Object?> raw;

  /// The address that was looked up. Absent when a `fields` filter leaves it out.
  final String? ip;

  /// Location. Null when filtered out.
  final GeoLocation? geoLocation;

  /// Time zone. Null when filtered out.
  final Timezone? timezone;

  /// Flag. Null when filtered out.
  final Flag? flag;

  /// Currency. Null when filtered out or when the country has none.
  final Currency? currency;

  /// Network data. Null when filtered out.
  final Connection? connection;

  /// Basic signals. Null when filtered out.
  final Security? security;

  /// Parsed user agent. Null when filtered out.
  final UserAgent? userAgent;
}

/// One row of a bulk reply. Rows are flat: the fields sit next to `success`.
class BulkItem {
  BulkItem._({
    required this.success,
    required this.ip,
    this.data,
    this.message,
    this.error,
  });

  /// Creates a [BulkItem] from one element of `data.responseArray`.
  factory BulkItem.fromJson(Map<String, Object?> json) {
    final ok = json['success'] == true;
    return BulkItem._(
      success: ok,
      ip: _string(json['ip']),
      data: ok ? IpData.fromJson(json) : null,
      message: _string(json['message']),
      error: _string(json['error']),
    );
  }

  /// Whether this address was looked up.
  final bool success;

  /// The address this row is for.
  final String? ip;

  /// The lookup result when [success] is true.
  final IpData? data;

  /// Why the row has no data, when [success] is false (for example for a
  /// reserved or malformed address).
  final String? message;

  /// Error code when a quota or access check failed before the lookup, for
  /// example `rate_limit_exceeded`.
  final String? error;
}
