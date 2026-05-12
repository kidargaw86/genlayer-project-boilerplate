import 'package:flutter/material.dart';
import 'package:mobile/core/api_device_info.dart';
import 'package:mobile/features/dashboard/domain/entities/delivery_address.dart';
import 'package:mobile/features/dashboard/domain/usecases/update_delivery_address_use_case.dart';

/// Edit an existing saved delivery address (text fields; coords unchanged).
class DeliveryAddressFormScreen extends StatefulWidget {
  const DeliveryAddressFormScreen({
    super.key,
    required this.existing,
    required this.updateCase,
  });

  final DeliveryAddress existing;
  final UpdateDeliveryAddressUseCase updateCase;

  @override
  State<DeliveryAddressFormScreen> createState() =>
      _DeliveryAddressFormScreenState();
}

class _DeliveryAddressFormScreenState extends State<DeliveryAddressFormScreen> {
  late final TextEditingController _labelCtrl;
  late final TextEditingController _lineCtrl;
  var _makeDefault = false;
  var _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _labelCtrl = TextEditingController(text: e.label);
    _lineCtrl = TextEditingController(text: e.addressLine);
    _makeDefault = e.isDefault;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _lineCtrl.dispose();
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

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final device = await buildApiDeviceInfoPayload();
      final e = widget.existing;
      await widget.updateCase(
        id: e.id,
        label: label,
        addressLine: line,
        latitude: e.latitude,
        longitude: e.longitude,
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
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
        ),
        title: const Text('Edit address'),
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
