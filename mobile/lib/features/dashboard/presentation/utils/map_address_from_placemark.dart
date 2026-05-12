import 'package:geocoding/geocoding.dart';

/// Normalized lines from geocoder for map UI and [address_line] (API).
class MapAddressParts {
  const MapAddressParts({
    required this.addressLine,
    this.city,
    required this.displayLine,
  });

  final String addressLine;
  final String? city;
  final String displayLine;
}

String _trim127(String s, int max) {
  final t = s.trim();
  if (t.length <= max) {
    return t;
  }
  return t.substring(0, max);
}

/// Builds street line and city/region line from geocoder output.
MapAddressParts? mapAddressPartsFromPlacemark(Placemark p) {
  final streetBits = <String>[
    if (p.subThoroughfare != null && p.subThoroughfare!.trim().isNotEmpty)
      p.subThoroughfare!.trim(),
    if (p.thoroughfare != null && p.thoroughfare!.trim().isNotEmpty)
      p.thoroughfare!.trim(),
  ];
  var line = streetBits.join(' ');
  if (line.isEmpty && p.street != null && p.street!.trim().isNotEmpty) {
    line = p.street!.trim();
  }
  if (line.isEmpty && p.name != null && p.name!.trim().isNotEmpty) {
    line = p.name!.trim();
  }

  final cityBits = <String>[
    if (p.locality != null && p.locality!.trim().isNotEmpty) p.locality!.trim(),
    if (p.administrativeArea != null &&
        p.administrativeArea!.trim().isNotEmpty)
      p.administrativeArea!.trim(),
    if (p.postalCode != null && p.postalCode!.trim().isNotEmpty)
      p.postalCode!.trim(),
    if (p.country != null && p.country!.trim().isNotEmpty) p.country!.trim(),
  ];
  final city = cityBits.join(', ');

  if (line.isEmpty && city.isEmpty) {
    return null;
  }

  final addressLine = _trim127(line.isEmpty ? city : line, 255);
  final cityField = city.isEmpty ? null : _trim127(city, 120);
  final display = [
    if (addressLine.isNotEmpty) addressLine,
    if (cityField != null && cityField.isNotEmpty) cityField,
  ].join(', ');

  return MapAddressParts(
    addressLine: addressLine,
    city: cityField,
    displayLine: display,
  );
}
