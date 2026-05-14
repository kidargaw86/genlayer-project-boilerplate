// Improvements:
// 1. Added _isMapMoving to prevent race conditions.
// 2. Disabled "Continue" button while geocoding or moving.
// 3. Added better error handling for the search flow.
// 4. Integrated 'isLoading' state more deeply into the UI.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mobile/core/api_device_info.dart';
import 'package:mobile/core/location_service.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/core/widgets/genbo_curved_screen_header.dart';
import 'package:mobile/core/widgets/genbo_primary_button.dart';
import 'package:mobile/features/dashboard/domain/usecases/create_delivery_address_use_case.dart';
import 'package:mobile/features/dashboard/presentation/utils/map_address_from_placemark.dart';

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

  bool _bootstrapping = false;
  bool _geocodeBusy = false;
  bool _isMapMoving = false; // Prevent saving while map is sliding
  bool _saving = false;
  bool _makeDefault = false;

  String? _error;
  String? _searchHint;
  Timer? _debounce;
  final LocationService _locationService = LocationService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _bootstrapUserLocation(),
    );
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
      final latLng = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _cameraTarget = latLng;
        _bootstrapping = false;
      });
      // Initial geocode for the user's current spot
      _reverseGeocode();
    } catch (_) {
      if (!mounted) return;
      setState(() => _bootstrapping = false);
    }
  }

  void _onCameraMoveStarted() {
    setState(() {
      _isMapMoving = true;
      _searchHint = null; // Clear hints when user starts interacting
    });
  }

  void _onCameraIdle() {
    setState(() => _isMapMoving = false);
    _scheduleReverseGeocode();
  }

  void _scheduleReverseGeocode() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _reverseGeocode);
  }

  Future<void> _reverseGeocode() async {
    if (!mounted) return;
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
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _geocodeBusy = false;
        _resolved = null;
        _error = "Couldn't resolve address. Try moving the pin.";
      });
    }
  }

  Future<void> _searchSubmitted() async {
    final query = _searchCtrl.text.trim();
    if (query.isEmpty) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _geocodeBusy = true;
      _error = null;
    });

    try {
      final locations = await locationFromAddress(query);
      if (!mounted) return;

      if (locations.isEmpty) {
        setState(() {
          _searchHint = 'Location not found.';
          _geocodeBusy = false;
        });
        return;
      }

      final loc = locations.first;
      final latLng = LatLng(loc.latitude, loc.longitude);

      _mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
      // Target update happens via onCameraMove, but we force it here for accuracy
      _cameraTarget = latLng;
      _reverseGeocode();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _geocodeBusy = false;
        _searchHint = 'Search unavailable. Check your connection.';
      });
    }
  }

  Future<void> _continue() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Please give this address a name (e.g. Home).');
      return;
    }

    // Safety check: Don't allow saving if we haven't resolved the address yet
    if (_resolved == null || _resolved!.addressLine.isEmpty || _geocodeBusy) {
      setState(() => _error = 'Please wait for the address to load.');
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
        _error = "Failed to save address. Please try again.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canContinue =
        !_geocodeBusy && !_isMapMoving && !_saving && _resolved != null;
    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header & Search
          _buildHeader(topPadding),

          // Map Section
          Expanded(
            child:
                _bootstrapping
                    ? const Center(
                      child: CircularProgressIndicator(
                        color: GenboColors.coral,
                      ),
                    )
                    : Stack(
                      children: [
                        GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: _cameraTarget,
                            zoom: 15,
                          ),
                          myLocationButtonEnabled: false,
                          zoomControlsEnabled: false,
                          onMapCreated: (c) => _mapController = c,
                          onCameraMoveStarted: _onCameraMoveStarted,
                          onCameraMove: (pos) => _cameraTarget = pos.target,
                          onCameraIdle: _onCameraIdle,
                        ),
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.only(
                              bottom: 35,
                            ), // Offset for pin tip
                            child: Icon(
                              Icons.location_on,
                              color: GenboColors.coral,
                              size: 48,
                            ),
                          ),
                        ),
                        if (_geocodeBusy)
                          const Positioned(
                            top: 16,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Card(
                                shape: StadiumBorder(),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: GenboColors.coral,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
          ),

          // Bottom Form
          _buildBottomForm(canContinue),
        ],
      ),
    );
  }

  Widget _buildHeader(double topPadding) {
    return GenboCurvedScreenHeader(
      padding: EdgeInsets.fromLTRB(8, topPadding + 8, 16, 20),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const Expanded(
                child: Text(
                  'Set Delivery Location',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchCtrl,
            onSubmitted: (_) => _searchSubmitted(),
            decoration: InputDecoration(
              hintText: 'Search for a street or area...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.my_location, color: GenboColors.coral),
                onPressed: _bootstrapUserLocation,
              ),
              fillColor: Colors.white,
              filled: true,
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
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomForm(bool canContinue) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.paddingOf(context).bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('ADDRESS', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 4),
          Text(
            _isMapMoving
                ? 'Locating...'
                : (_resolved?.displayLine ?? 'Move map to select'),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleCtrl,
            decoration: InputDecoration(
              labelText: 'Label (e.g., Home, Office)',
              fillColor: GenboColors.surfaceWash,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SwitchListTile(
            title: const Text('Default Address'),
            value: _makeDefault,
            onChanged: (v) => setState(() => _makeDefault = v),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(
                _error!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
          GenboPrimaryButton(
            label: _saving ? 'Saving...' : 'Confirm Location',
            onPressed: canContinue ? _continue : null,
          ),
        ],
      ),
    );
  }
}
