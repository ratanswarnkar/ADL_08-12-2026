import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/e-commerce/cart/view/address_map_picker.dart';
import 'package:grandMastii/features/e-commerce/model/address.dart';
import 'package:grandMastii/features/e-commerce/provider/address_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

class AddressManagementPage extends ConsumerStatefulWidget {
  const AddressManagementPage({
    super.key,
    required this.userId,
    this.selectedAddressId,
    this.selectionMode = true,
  });

  final int userId;
  final int? selectedAddressId;
  final bool selectionMode;

  @override
  ConsumerState<AddressManagementPage> createState() =>
      _AddressManagementPageState();
}

class _AddressManagementPageState extends ConsumerState<AddressManagementPage> {
  int? _selectedAddressId;

  @override
  void initState() {
    super.initState();
    _selectedAddressId = widget.selectedAddressId;
  }

  EcomAddress? _resolveSelectedAddress(List<EcomAddress> addresses) {
    if (addresses.isEmpty) return null;

    if (_selectedAddressId != null) {
      for (final address in addresses) {
        if (address.id == _selectedAddressId) return address;
      }
    }

    for (final address in addresses) {
      if (address.isDefaultAddress) return address;
    }

    return addresses.first;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.userId <= 0) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0x44FF1493),
          title: const AppText('Saved Addresses', color: Colors.white),
        ),
        body: const Center(child: AppText('Please login to manage addresses')),
      );
    }

    final addressesAsync = ref.watch(ecomAddressListProvider(widget.userId));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0x44FF1493),
        title: const AppText(
          'Saved Addresses',
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _startAddNewAddressFlow(context),
            icon: const Icon(Icons.add, color: Colors.white),
            label: const AppText('Add New', color: Colors.white),
          ),
        ],
      ),
      body: addressesAsync.when(
        data: (addresses) {
          if (addresses.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppText('No saved addresses found.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => _startAddNewAddressFlow(context),
                    child: const AppText('Add Address', color: Colors.white),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            itemCount: addresses.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, index) {
              final item = addresses[index];
              final selected = item.id == _selectedAddressId;

              return ListTile(
                leading: Icon(
                  Icons.location_on_outlined,
                  color: selected ? Colors.blue : Colors.black54,
                ),
                title: AppText(item.name, fontWeight: FontWeight.w700),
                subtitle: AppText(item.fullAddress, fontSize: 12),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'edit') {
                      final updated = await _openAddressFormSheet(
                        context,
                        prefilledLocation:
                            item.addressLine2 ?? item.fullAddress,
                        editAddress: item,
                      );
                      if (updated != null && mounted) {
                        setState(() => _selectedAddressId = updated.id);
                        if (widget.selectionMode) {
                          Navigator.of(context).pop(updated);
                        }
                      }
                      return;
                    }

                    final shouldDelete = await showDialog<bool>(
                      context: context,
                      builder: (dialogCtx) {
                        return AlertDialog(
                          title: const AppText('Delete address'),
                          content: const AppText(
                            'Are you sure you want to delete this address?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(dialogCtx).pop(false),
                              child: const AppText('Cancel'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(dialogCtx).pop(true),
                              child: const AppText('Delete'),
                            ),
                          ],
                        );
                      },
                    );

                    if (shouldDelete != true || !mounted) return;

                    final repo = ref.read(ecomAddressRepositoryProvider);
                    final response = await repo.deleteAddress(
                      userId: widget.userId,
                      addressId: item.id,
                    );

                    if (!mounted) return;

                    if (!response.isSuccess) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: AppText(
                            response.error?.message ??
                                'Unable to delete address',
                          ),
                        ),
                      );
                      return;
                    }

                    ref.invalidate(ecomAddressListProvider(widget.userId));
                    final latest = await ref.read(
                      ecomAddressListProvider(widget.userId).future,
                    );

                    if (!mounted) return;

                    if (_selectedAddressId == item.id) {
                      final next = _resolveSelectedAddress(latest);
                      setState(() => _selectedAddressId = next?.id);
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: AppText('Address deleted successfully'),
                      ),
                    );
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: AppText('Edit')),
                    PopupMenuItem(value: 'delete', child: AppText('Delete')),
                  ],
                ),
                selected: selected,
                onTap: () {
                  setState(() => _selectedAddressId = item.id);
                  if (widget.selectionMode) {
                    Navigator.of(context).pop(item);
                  }
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: AppText('Failed to load addresses: $e')),
      ),
    );
  }

  Future<void> _startAddNewAddressFlow(BuildContext context) async {
    final selection = await showModalBottomSheet<String>(
      context: context,
      builder: (optCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppText(
                  'Where do you want us to deliver the order?',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                const SizedBox(height: 8),
                const AppText('This will help with the right map location'),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(optCtx).pop('away'),
                    child: const AppText(
                      'Away from my location',
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(optCtx).pop('current'),
                    child: const AppText('Use current location'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || selection == null) return;

    final useCurrentLocation = selection == 'current';
    final mapAddress = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => AddressMapPickerPage(
          useCurrentLocation: useCurrentLocation,
          autoConfirmCurrentLocation: useCurrentLocation,
        ),
      ),
    );

    if (!mounted || mapAddress == null || mapAddress.isEmpty) return;

    final saved = await _openAddressFormSheet(
      context,
      prefilledLocation: mapAddress,
    );

    if (saved != null && mounted) {
      setState(() => _selectedAddressId = saved.id);
      if (widget.selectionMode) {
        Navigator.of(context).pop(saved);
      }
    }
  }

  Future<EcomAddress?> _openAddressFormSheet(
    BuildContext context, {
    required String prefilledLocation,
    EcomAddress? editAddress,
  }) async {
    var name = editAddress?.name ?? '';
    var mobile = editAddress?.mobile ?? '';
    var line1 = editAddress?.addressLine1 ?? '';
    var locality = editAddress?.addressLine2?.trim().isNotEmpty == true
        ? editAddress!.addressLine2!
        : prefilledLocation;
    var city = editAddress?.city ?? '';
    var state = editAddress?.state ?? '';
    var pincode = editAddress?.pincode ?? '';

    final savedAddress = await showModalBottomSheet<EcomAddress>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) {
        bool isSaving = false;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: SingleChildScrollView(
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppText(
                            editAddress == null
                                ? 'Add Address'
                                : 'Edit Address',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: line1,
                        onChanged: (value) => line1 = value,
                        decoration: const InputDecoration(
                          labelText: 'Flat/House/Building name *',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: locality,
                        onChanged: (value) => locality = value,
                        decoration: const InputDecoration(
                          labelText: 'Area / Sector / Locality *',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: name,
                        onChanged: (value) => name = value,
                        decoration: const InputDecoration(
                          labelText: 'Full name *',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: mobile,
                        onChanged: (value) => mobile = value,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: '10-digit mobile number *',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: city,
                        onChanged: (value) => city = value,
                        decoration: const InputDecoration(labelText: 'City *'),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: state,
                        onChanged: (value) => state = value,
                        decoration: const InputDecoration(labelText: 'State *'),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: pincode,
                        onChanged: (value) => pincode = value,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Pincode *',
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  name = name.trim();
                                  mobile = mobile.trim();
                                  line1 = line1.trim();
                                  locality = locality.trim();
                                  city = city.trim();
                                  state = state.trim();
                                  pincode = pincode.trim();

                                  if (name.isEmpty ||
                                      mobile.length < 10 ||
                                      line1.isEmpty ||
                                      locality.isEmpty ||
                                      city.isEmpty ||
                                      state.isEmpty ||
                                      pincode.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Please fill all required fields',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  setModalState(() => isSaving = true);

                                  final req = AddEditEcomAddressRequest(
                                    userId: widget.userId,
                                    id: editAddress?.id,
                                    name: name,
                                    mobile: mobile,
                                    addressLine1: line1,
                                    addressLine2: locality,
                                    city: city,
                                    state: state,
                                    pincode: pincode,
                                    isDefault: 1,
                                  );

                                  final repo = ref.read(
                                    ecomAddressRepositoryProvider,
                                  );
                                  final response = await repo.addOrEditAddress(
                                    req,
                                  );

                                  if (!mounted) return;

                                  if (!response.isSuccess) {
                                    setModalState(() => isSaving = false);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: AppText(
                                          response.error?.message ??
                                              'Unable to save address',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  ref.invalidate(
                                    ecomAddressListProvider(widget.userId),
                                  );
                                  final latest = await ref.read(
                                    ecomAddressListProvider(
                                      widget.userId,
                                    ).future,
                                  );

                                  EcomAddress? selected;
                                  if (editAddress != null) {
                                    for (final address in latest) {
                                      if (address.id == editAddress.id) {
                                        selected = address;
                                        break;
                                      }
                                    }
                                  }

                                  selected ??= _resolveSelectedAddress(latest);
                                  selected ??= latest.isNotEmpty
                                      ? latest.first
                                      : null;

                                  if (!mounted) return;
                                  Navigator.pop(ctx, selected);
                                },
                          child: isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const AppText(
                                  'Save address',
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    return savedAddress;
  }
}
