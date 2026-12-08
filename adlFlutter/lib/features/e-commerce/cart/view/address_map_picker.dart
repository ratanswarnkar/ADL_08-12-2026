import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:http/http.dart' as http;

class AddressMapPickerPage extends StatefulWidget {
  const AddressMapPickerPage({
    super.key,
    this.useCurrentLocation = false,
    this.autoConfirmCurrentLocation = false,
  });

  final bool useCurrentLocation;
  final bool autoConfirmCurrentLocation;

  @override
  State<AddressMapPickerPage> createState() => _AddressMapPickerPageState();
}

class _AddressMapPickerPageState extends State<AddressMapPickerPage> {
  static const LatLng _kDefault = LatLng(26.8467, 80.9462); // Lucknow

  GoogleMapController? _mapController;

  LatLng _selectedLatLng = _kDefault;
  String _selectedAddress = '';
  Marker? _marker;
  bool _isResolvingAddress = false;
  bool _isFetchingCurrentLocation = false;
  bool _hasLocationPermission = false;

  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;
  List<dynamic> _predictions = [];
  StreamSubscription<Position>? _positionSubscription;
  DateTime? _lastReverseGeocodeAt;
  bool _hasAutoConfirmed = false;

  String get _apiKey => "<REDACTED_GOOGLE_MAPS_API_KEY>";

  @override
  void initState() {
    super.initState();
    _marker = Marker(markerId: const MarkerId('selected'), position: _kDefault);
    unawaited(_resolveAddressFromLatLng(_kDefault));
    if (widget.useCurrentLocation) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _moveToCurrentLocation(startTracking: false);

        if (widget.autoConfirmCurrentLocation && mounted) {
          _confirmLocation();
        }
      });
    }
    // if (widget.useCurrentLocation) {
    //   WidgetsBinding.instance.addPostFrameCallback((_) {
    //     unawaited(_moveToCurrentLocation(startTracking: true));
    //   });
    // }
  }

  /// 🔍 Search typing
  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (value.isEmpty) {
        setState(() => _predictions = []);
        return;
      }
      _fetchSuggestions(value);
    });
  }

  /// 🔍 Get suggestions
  Future<void> _fetchSuggestions(String input) async {
    try {
      final url = Uri.https(
        "maps.googleapis.com",
        "/maps/api/place/autocomplete/json",
        {"input": input, "key": _apiKey, "components": "country:in"},
      );

      final res = await http.get(url);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        if (data["status"] != "OK") {
          debugPrint("Autocomplete Error: ${data["status"]}");
          return;
        }

        setState(() {
          _predictions = data["predictions"] ?? [];
        });
      }
    } catch (e) {
      debugPrint("ERROR: $e");
    }
  }

  /// 📍 Select suggestion
  Future<void> _selectPlace(String placeId) async {
    try {
      final url = Uri.https(
        "maps.googleapis.com",
        "/maps/api/place/details/json",
        {
          "place_id": placeId,
          "key": _apiKey,
          "fields": "geometry,formatted_address",
        },
      );

      final res = await http.get(url);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        if (data["status"] != "OK") {
          debugPrint("API Error: ${data["status"]}");
          return;
        }

        final result = data["result"];
        if (result == null || result["geometry"] == null) return;

        final location = result["geometry"]["location"];

        final latLng = LatLng(location["lat"], location["lng"]);
        final address = result["formatted_address"]?.toString() ?? '';

        setState(() {
          _selectedLatLng = latLng;
          _marker = Marker(
            markerId: const MarkerId("selected"),
            position: latLng,
          );
          _predictions = [];
          _selectedAddress = address;
          _searchController.text = address;
        });

        _mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
      }
    } catch (e) {
      debugPrint("ERROR: $e");
    }
  }

  Future<String?> _getCurrentAddressDirect() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final lat = position.latitude;
      final lng = position.longitude;

      /// 🔥 Reverse geocode
      final url = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
        'latlng': '$lat,$lng',
        'key': 'YOUR_API_KEY',
      });

      final res = await http.get(url);
      final data = jsonDecode(res.body);

      if (data['status'] == 'OK') {
        return data['results'][0]['formatted_address'];
      }

      return "$lat,$lng";
    } catch (e) {
      debugPrint("Direct location error: $e");
      return null;
    }
  }

  /// 📍 Tap on map
  Future<void> _onMapTap(LatLng latLng) async {
    _stopLocationTracking();
    setState(() {
      _selectedLatLng = latLng;
      _marker = Marker(markerId: const MarkerId('selected'), position: latLng);
    });
    await _resolveAddressFromLatLng(latLng);
  }

  Future<bool> _ensureLocationPermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        _showMessage(
          'Location permission permanently denied. Please enable from app settings.',
        );
      }
      unawaited(Geolocator.openAppSettings());
      return false;
    }

    final granted =
        permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;

    if (mounted) {
      setState(() => _hasLocationPermission = granted);
      if (!granted) {
        _showMessage('Location permission is required for current location.');
      }
    }
    return granted;
  }

  Future<void> _moveToCurrentLocation({bool startTracking = false}) async {
    if (_isFetchingCurrentLocation) return;

    setState(() => _isFetchingCurrentLocation = true);

    try {
      /// 1️⃣ Check GPS
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showMessage("Turn ON location (GPS)");
        await Geolocator.openLocationSettings();
        return;
      }

      /// 2️⃣ Permission
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage("Permission permanently denied. Enable from settings");
        await Geolocator.openAppSettings();
        return;
      }

      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        _showMessage("Location permission required");
        return;
      }

      /// 3️⃣ GET LOCATION (NO TIME LIMIT ❗)
      Position? position;

      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
      } catch (e) {
        debugPrint("High accuracy failed, trying last known...");

        position = await Geolocator.getLastKnownPosition();
      }

      /// 4️⃣ FINAL FAIL SAFE
      if (position == null) {
        _showMessage("Still unable to get location 😕");
        return;
      }

      final latLng = LatLng(position.latitude, position.longitude);

      setState(() {
        _selectedLatLng = latLng;
        _marker = Marker(
          markerId: const MarkerId('selected'),
          position: latLng,
        );
      });

      await _resolveAddressFromLatLng(latLng);

      _mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));

      if (widget.autoConfirmCurrentLocation && mounted) {
        _confirmLocation();
      }

      if (startTracking) {
        _startLocationTracking();
      }
    } catch (e) {
      debugPrint("LOCATION ERROR: $e");
      _showMessage("Error getting location");
    } finally {
      if (mounted) {
        setState(() => _isFetchingCurrentLocation = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _startLocationTracking() {
    _positionSubscription?.cancel();
    _positionSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 20,
          ),
        ).listen((position) async {
          if (!mounted) return;

          final latLng = LatLng(position.latitude, position.longitude);
          setState(() {
            _selectedLatLng = latLng;
            _marker = Marker(
              markerId: const MarkerId('selected'),
              position: latLng,
            );
          });

          final shouldResolve =
              _lastReverseGeocodeAt == null ||
              DateTime.now().difference(_lastReverseGeocodeAt!).inSeconds >= 5;
          if (shouldResolve) {
            _lastReverseGeocodeAt = DateTime.now();
            await _resolveAddressFromLatLng(latLng);
          }
        });
  }

  void _stopLocationTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  Future<void> _resolveAddressFromLatLng(LatLng latLng) async {
    if (!mounted) return;
    setState(() => _isResolvingAddress = true);

    try {
      final url = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
        'latlng': '${latLng.latitude},${latLng.longitude}',
        'key': _apiKey,
      });

      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'OK' && (data['results'] as List).isNotEmpty) {
          final address =
              data['results'][0]['formatted_address']?.toString() ?? '';
          if (!mounted) return;
          setState(() {
            _selectedAddress = address;
            _searchController.text = address;
          });
        }
      }
    } catch (e) {
      debugPrint('Reverse geocode error: $e');
    } finally {
      if (mounted) {
        setState(() => _isResolvingAddress = false);
      }
    }
  }

  /// ✅ Confirm
  void _confirmLocation() {
    final fallback =
        '${_selectedLatLng.latitude.toStringAsFixed(6)},${_selectedLatLng.longitude.toStringAsFixed(6)}';
    Navigator.pop(
      context,
      _selectedAddress.trim().isNotEmpty ? _selectedAddress : fallback,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _stopLocationTracking();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const AppText("Select Location"),
        backgroundColor: Color(0x44FF1493),
      ),
      body: Stack(
        children: [
          /// 🗺️ Map
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: _kDefault,
              zoom: 14,
            ),
            onMapCreated: (c) {
              _mapController = c;
              if (widget.useCurrentLocation) {
                unawaited(_moveToCurrentLocation(startTracking: true));
              }
            },

            myLocationEnabled: _hasLocationPermission,
            myLocationButtonEnabled: false,
            markers: _marker != null ? {_marker!} : {},
            onTap: _onMapTap,
          ),

          /// 🔍 Search Box
          Positioned(
            top: 10,
            left: 12,
            right: 12,
            child: Column(
              children: [
                Material(
                  elevation: 3,
                  borderRadius: BorderRadius.circular(8),
                  child: TextField(
                    textInputAction: TextInputAction.search,
                    keyboardType: TextInputType.text,
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: const InputDecoration(
                      hintText: "Search location...",
                      prefixIcon: Icon(Icons.search),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(12),
                    ),
                  ),
                ),

                /// 🔽 Suggestions
                if (_predictions.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SizedBox(
                      height: 200,
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _predictions.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final p = _predictions[index];
                          return ListTile(
                            title: Text(p["description"]),
                            onTap: () => _selectPlace(p["place_id"]),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),

          /// ✅ Confirm Button
          Positioned(
            bottom: 112,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.place, color: Colors.redAccent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _selectedAddress.trim().isNotEmpty
                          ? _selectedAddress
                          : 'Fetching selected address...',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  if (_isResolvingAddress)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 170,
            right: 16,
            child: FloatingActionButton.small(
              heroTag: 'current_location_btn',
              onPressed: _isFetchingCurrentLocation
                  ? null
                  : () => _moveToCurrentLocation(startTracking: true),
              child: _isFetchingCurrentLocation
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
            ),
          ),

          Positioned(
            bottom: 50,
            left: 16,
            right: 16,
            child: ElevatedButton(
              onPressed: _confirmLocation,
              child: const Text("Confirm Location"),
            ),
          ),
        ],
      ),
    );
  }
}
