import 'package:flutter/material.dart';
import 'package:mobile/core/api_device_info.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/features/dashboard/domain/entities/delivery_address.dart';
import 'package:mobile/features/dashboard/domain/usecases/create_delivery_address_use_case.dart';
import 'package:mobile/features/dashboard/domain/usecases/update_delivery_address_use_case.dart';

/// Create (`existing == null`) or edit a saved delivery address.
class DeliveryAddressFormScreen extends StatefulWidget {
  const DeliveryAddressFormScreen({
    super.key,
    this.existing,
    required this.createCase,
    required this.updateCase,
  });

  final DeliveryAddress? existing;
  final CreateDeliveryAddressUseCase createCase;
  final UpdateDeliveryAddressUseCase updateCase;

  @override
  State<DeliveryAddressFormScreen> createState() =>
      _DeliveryAddressFormScreenState();
}

class _DeliveryAddressFormScreenState extends State<DeliveryAddressFormScreen> {
  late final TextEditingController _labelCtrl;
  late final TextEditingController _lineCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _latCtrl;
  late final TextEditingController _lngCtrl;
  var _makeDefault = false;
  var _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _labelCtrl = TextEditingController(text: e?.label ?? '');
    _lineCtrl = TextEditingController(text: e?.addressLine ?? '');
    _cityCtrl = TextEditingController(text: e?.city ?? '');
    final latStr = e?.latitude;
    final lngStr = e?.longitude;
    _latCtrl = TextEditingController(
      text: latStr != null ? '$latStr' : '',
    );
    _lngCtrl = TextEditingController(
      text: lngStr != null ? '$lngStr' : '',
    );
    _makeDefault = e?.isDefault ?? false;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _lineCtrl.dispose();
    _cityCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final label = _labelCtrl.text.trim();
    final line = _lineCtrl.text.trim();
    if (label.isEmpty || line.isEmpty) {
      setState(() {
        _error = 'Name and street / building are required.';
      });
      return;
    }

    final latRaw = _latCtrl.text.trim();
    final lngRaw = _lngCtrl.text.trim();
    double? lat;
    double? lng;
    if (latRaw.isNotEmpty || lngRaw.isNotEmpty) {
      if (latRaw.isEmpty || lngRaw.isEmpty) {
        setState(() {
          _error = 'Enter both latitude and longitude, or leave both empty.';
        });
        return;
      }
      lat = double.tryParse(latRaw);
      lng = double.tryParse(lngRaw);
      if (lat == null || lng == null) {
        setState(() => _error = 'Coordinates must be valid numbers.');
        return;
      }
      if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
        setState(() {
          _error = 'Latitude must be between −90 and 90; '
              'longitude between −180 and 180.';
        });
        return;
      }
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final device = await buildApiDeviceInfoPayload();
      if (widget.existing == null) {
        await widget.createCase(
          label: label,
          addressLine: line,
          city: _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim(),
          latitude: lat,
          longitude: lng,
          isDefault: _makeDefault,
          deviceInfo: device,
        );
      } else {
        await widget.updateCase(
          id: widget.existing!.id,
          label: label,
          addressLine: line,
          city: _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim(),
          latitude: lat,
          longitude: lng,
          isDefault: _makeDefault,
          deviceInfo: device,
        );
      }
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
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
        ),
        title: Text(isEdit ? 'Edit address' : 'Add address'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving…' : 'Save'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _labelCtrl,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. Home',
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _lineCtrl,
              decoration: const InputDecoration(
                labelText: 'Street / building',
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cityCtrl,
              decoration: const InputDecoration(
                labelText: 'City, region, postal (optional)',
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
            Text(
              'Map pin (optional)',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: GenboColors.label,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _latCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Latitude',
                      hintText: 'e.g. 9.03',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _lngCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Longitude',
                      hintText: 'e.g. 38.75',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Set as default'),
              value: _makeDefault,
              onChanged: _saving
                  ? null
                  : (v) => setState(() => _makeDefault = v),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              SelectableText.rich(
                TextSpan(
                  text: _error,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
