// Maps: add `GOOGLE_MAPS_API_KEY=...` to android/local.properties (Android).
// iOS: set non-empty `GMSApiKey` in ios/Runner/Info.plist (or Xcode build
// settings), then run `pod install` under ios/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mobile/core/api_device_info.dart';
import 'package:mobile/core/location_service.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/features/dashboard/domain/usecases/create_delivery_address_use_case.dart';
import 'package:mobile/features/dashboard/presentation/utils/map_address_from_placemark.dart';

/// Map-first flow to add an address (title + geocoded street line).
class SelectDeliveryLocationScreen extends StatefulWidget {
  const SelectDeliveryLocationScreen({super.key, required this.create});

  final CreateDeliveryAddressUseCase create;

  @override
  State<SelectDeliveryLocationScreen> createState() =>
      _SelectDeliveryLocationScreenState();
}

class _SelectDeliveryLocationScreenState
    extends State<SelectDeliveryLocationScreen> {
  static const LatLng _fallbackTarget = LatLng(30.2672, -97.7431);

  final _searchCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  GoogleMapController? _mapController;
  LatLng _cameraTarget = _fallbackTarget;
  MapAddressParts? _resolved;
  var _bootstrapping = true;
  var _geocodeBusy = false;
  var _saving = false;
  var _makeDefault = false;
  String? _error;
  String? _searchHint;
  Timer? _debounce;
  final LocationService _locationService = LocationService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bootstrapUserLocation();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _bootstrapUserLocation() async {
    try {
      final pos = await _locationService.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _cameraTarget = LatLng(pos.latitude, pos.longitude);
        _bootstrapping = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _cameraTarget = _fallbackTarget;
        _bootstrapping = false;
      });
    }
  }

  void _scheduleReverseGeocode() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), _reverseGeocode);
  }

  Future<void> _reverseGeocode() async {
    setState(() {
      _geocodeBusy = true;
      _error = null;
    });
    try {
      final list = await placemarkFromCoordinates(
        _cameraTarget.latitude,
        _cameraTarget.longitude,
      );
      if (!mounted) return;
      final parts =
          list.isEmpty ? null : mapAddressPartsFromPlacemark(list.first);
      setState(() {
        _geocodeBusy = false;
        _resolved = parts;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _geocodeBusy = false;
        _resolved = null;
      });
    }
  }

  Future<void> _searchSubmitted() async {
    final q = _searchCtrl.text.trim();
    if (q.isEmpty) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _searchHint = null;
      _error = null;
    });
    try {
      final found = await locationFromAddress(q);
      if (!mounted) return;
      if (found.isEmpty) {
        setState(() => _searchHint = 'No results for that search.');
        return;
      }
      final loc = found.first;
      final latLng = LatLng(loc.latitude, loc.longitude);
      setState(() => _cameraTarget = latLng);
      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(latLng, 16),
      );
      await _reverseGeocode();
    } catch (e) {
      if (!mounted) return;
      setState(() => _searchHint = 'Search failed. Try a different query.');
    }
  }

  Future<void> _goToMyLocation() async {
    setState(() => _error = null);
    try {
      final pos = await _locationService.getCurrentPosition();
      if (!mounted) return;
      final latLng = LatLng(pos.latitude, pos.longitude);
      setState(() => _cameraTarget = latLng);
      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(latLng, 16),
      );
      await _reverseGeocode();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  Future<void> _continue() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Please enter an address title.');
      return;
    }
    if (_resolved == null || _resolved!.addressLine.isEmpty) {
      setState(() {
        _error =
            'Pick a point on the map or search so the address '
            'can be filled in.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final device = await buildApiDeviceInfoPayload();
      await widget.create(
        label: title,
        addressLine: _resolved!.addressLine,
        latitude: _cameraTarget.latitude,
        longitude: _cameraTarget.longitude,
        isDefault: _makeDefault,
        deviceInfo: device,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: GenboColors.coral,
            padding: EdgeInsets.fromLTRB(4, top + 4, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed:
                          _saving ? null : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    Expanded(
                      child: Text(
                        'Select location',
                        textAlign: TextAlign.center,
                        style: Theme.of(
                          context,
                        ).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: [
                        const SizedBox(width: 8),
                        const Icon(Icons.search, color: GenboColors.hint),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) => _searchSubmitted(),
                            decoration: const InputDecoration(
                              hintText: 'Search location',
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _saving ? null : _goToMyLocation,
                          icon: const Icon(
                            Icons.my_location,
                            color: GenboColors.coral,
                          ),
                          tooltip: 'My location',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _bootstrapping
                ? const Center(
                    child: CircularProgressIndicator(
                      color: GenboColors.coral,
                    ),
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: _cameraTarget,
                          zoom: 15,
                        ),
                        mapType: MapType.normal,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                        compassEnabled: false,
                        mapToolbarEnabled: false,
                        onMapCreated: (c) {
                          _mapController = c;
                          _reverseGeocode();
                        },
                        onCameraMove: (pos) {
                          _cameraTarget = pos.target;
                        },
                        onCameraIdle: _scheduleReverseGeocode,
                      ),
                      const IgnorePointer(
                        child: Center(
                          child: Icon(
                            Icons.location_on,
                            color: GenboColors.coral,
                            size: 44,
                          ),
                        ),
                      ),
                      if (_geocodeBusy)
                        const Positioned(
                          left: 0,
                          right: 0,
                          top: 12,
                          child: Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: GenboColors.coral,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          Material(
            color: Colors.white,
            elevation: 12,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                16 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Address title',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: GenboColors.label,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: GenboColors.coral,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _resolved?.displayLine ??
                              (_bootstrapping
                                  ? 'Finding your current location…'
                                  : 'Move the map or search to set an address'),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: _resolved == null
                                    ? GenboColors.hint
                                    : GenboColors.label,
                                height: 1.35,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _titleCtrl,
                    enabled: !_saving,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText: 'e.g. Home, Work',
                      filled: true,
                      fillColor: GenboColors.surfaceWash,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  if (_searchHint != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _searchHint!,
                      style: const TextStyle(
                        color: GenboColors.hint,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Set as default delivery address'),
                    value: _makeDefault,
                    onChanged:
                        _saving
                            ? null
                            : (v) => setState(() => _makeDefault = v),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    SelectableText.rich(
                      TextSpan(
                        text: _error,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : _continue,
                      style: FilledButton.styleFrom(
                        backgroundColor: GenboColors.coral,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: Text(_saving ? 'Saving…' : 'Continue'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
