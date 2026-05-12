import 'package:flutter/material.dart';
import 'package:mobile/core/api_client.dart';
import 'package:mobile/core/api_device_info.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/features/dashboard/data/data_sources/delivery_addresses_remote_data_source.dart';
import 'package:mobile/features/dashboard/data/repositories/delivery_addresses_repository_impl.dart';
import 'package:mobile/features/dashboard/domain/entities/delivery_address.dart';
import 'package:mobile/features/dashboard/domain/repositories/delivery_addresses_repository.dart';
import 'package:mobile/features/dashboard/domain/usecases/create_delivery_address_use_case.dart';
import 'package:mobile/features/dashboard/domain/usecases/delete_delivery_address_use_case.dart';
import 'package:mobile/features/dashboard/domain/usecases/fetch_delivery_addresses_use_case.dart';
import 'package:mobile/features/dashboard/domain/usecases/update_delivery_address_use_case.dart';
import 'package:mobile/features/dashboard/presentation/screens/delivery_address_form_screen.dart';
import 'package:mobile/features/dashboard/presentation/screens/select_delivery_location_screen.dart';

class _AddressPageDeps {
  _AddressPageDeps._(
    this.fetch,
    this.create,
    this.update,
    this.delete,
  );

  final FetchDeliveryAddressesUseCase fetch;
  final CreateDeliveryAddressUseCase create;
  final UpdateDeliveryAddressUseCase update;
  final DeleteDeliveryAddressUseCase delete;

  factory _AddressPageDeps.create() {
    final api = ApiClient();
    final remote = DeliveryAddressesRemoteDataSource(api);
    final DeliveryAddressesRepository repo =
        DeliveryAddressesRepositoryImpl(remote);
    return _AddressPageDeps._(
      FetchDeliveryAddressesUseCase(repo),
      CreateDeliveryAddressUseCase(repo),
      UpdateDeliveryAddressUseCase(repo),
      DeleteDeliveryAddressUseCase(repo),
    );
  }
}

/// Full-screen list of delivery addresses; pick one or manage entries.
class DeliveryAddressesScreen extends StatefulWidget {
  const DeliveryAddressesScreen({
    super.key,
    required this.onPickForDelivery,
  });

  final Future<void> Function(DeliveryAddress address) onPickForDelivery;

  @override
  State<DeliveryAddressesScreen> createState() =>
      _DeliveryAddressesScreenState();
}

class _DeliveryAddressesScreenState extends State<DeliveryAddressesScreen> {
  late final _AddressPageDeps _deps = _AddressPageDeps.create();

  List<DeliveryAddress>? _items;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loadError = null;
      _items = null;
    });
    try {
      final list = await _deps.fetch();
      if (!mounted) return;
      setState(() => _items = list);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadError = e);
    }
  }

  Future<void> _selectAndPop(DeliveryAddress address) async {
    await widget.onPickForDelivery(address);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _openCreate() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SelectDeliveryLocationScreen(
          create: _deps.create,
        ),
      ),
    );
    if (saved == true && mounted) {
      await _load();
    }
  }

  Future<void> _openEdit(DeliveryAddress address) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DeliveryAddressFormScreen(
          existing: address,
          updateCase: _deps.update,
        ),
      ),
    );
    if (saved == true && mounted) {
      await _load();
    }
  }

  Future<void> _confirmDelete(DeliveryAddress address) async {
    final reasonCtrl = TextEditingController();
    var busy = false;
    String? err;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              title: const Text('Remove address'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Why remove “${address.label}”? '
                      'This is kept for history.',
                      style: Theme.of(ctx).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: reasonCtrl,
                      enabled: !busy,
                      decoration: const InputDecoration(
                        labelText: 'Reason',
                        hintText: 'Required',
                      ),
                      maxLines: 3,
                      maxLength: 500,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    if (err != null) ...[
                      const SizedBox(height: 8),
                      SelectableText.rich(
                        TextSpan(
                          text: err,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: busy
                      ? null
                      : () => Navigator.pop(dialogCtx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: busy
                      ? null
                      : () async {
                          final r = reasonCtrl.text.trim();
                          if (r.isEmpty) {
                            setLocal(() => err = 'Please enter a reason.');
                            return;
                          }
                          setLocal(() {
                            busy = true;
                            err = null;
                          });
                          try {
                            final device = await buildApiDeviceInfoPayload();
                            await _deps.delete(
                              id: address.id,
                              deleteReason: r,
                              deviceInfo: device,
                            );
                            if (dialogCtx.mounted) {
                              Navigator.pop(dialogCtx);
                            }
                            await _load();
                          } catch (e) {
                            setLocal(() {
                              busy = false;
                              err = e.toString();
                            });
                          }
                        },
                  child: Text(busy ? 'Removing…' : 'Remove'),
                ),
              ],
            );
          },
        );
      },
    );
    reasonCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        leading: BackButton(
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Your addresses'),
      ),
      body: RefreshIndicator(
        color: GenboColors.coral,
        onRefresh: _load,
        child: _buildBody(context),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: _AddLocationFab(onTap: _openCreate),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loadError != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
        children: [
          SelectableText.rich(
            TextSpan(
              text: _loadError.toString(),
              style: const TextStyle(color: Colors.red, fontSize: 14),
            ),
          ),
        ],
      );
    }
    if (_items == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          Center(
            child: CircularProgressIndicator(
              color: GenboColors.coral,
            ),
          ),
        ],
      );
    }
    final list = _items!;
    if (list.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(32, 48, 32, 120),
        children: [
          Text(
            'No saved addresses yet.\nTap + in the bottom-left corner.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: GenboColors.hint,
                ),
          ),
        ],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final a = list[i];
        return _AddressListTile(
          address: a,
          onSelect: () => _selectAndPop(a),
          onEdit: () => _openEdit(a),
          onDelete: () => _confirmDelete(a),
        );
      },
    );
  }
}

class _AddressListTile extends StatelessWidget {
  const _AddressListTile({
    required this.address,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
  });

  final DeliveryAddress address;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final subtitle = address.cardSubtitle;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: Colors.white,
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: InkWell(
                onTap: onSelect,
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 8,
                    top: 18,
                    bottom: 18,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: const BoxDecoration(
                          color: GenboColors.locationPinAvatarFill,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: GenboColors.coral,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    address.label,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: GenboColors.label,
                                          fontSize: 17,
                                        ),
                                  ),
                                ),
                                if (address.isDefault)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: GenboColors.coral
                                          .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Default',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: GenboColors.coral,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              subtitle,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: GenboColors.hint,
                                    height: 1.35,
                                    fontSize: 13,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: GenboColors.label),
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit();
                } else if (value == 'delete') {
                  onDelete();
                }
              },
              itemBuilder: (ctx) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddLocationFab extends StatelessWidget {
  const _AddLocationFab({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: GenboColors.coral,
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.22),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const SizedBox(
          width: 58,
          height: 58,
          child: Icon(
            Icons.add_rounded,
            color: Colors.white,
            size: 34,
          ),
        ),
      ),
    );
  }
}
