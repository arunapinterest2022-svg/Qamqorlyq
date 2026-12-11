import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationPickerScreen extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final String? initialAddress;

  const LocationPickerScreen({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.initialAddress,
  });

  @override
  State<LocationPickerScreen> createState() =>
      _LocationPickerScreenState();
}

class _LocationPickerScreenState
    extends State<LocationPickerScreen> {
  static const Color brown = Color(0xFF76513D);
  static const Color cream = Color(0xFFF8F3ED);

  // Geocoding 5.x API
  final Geocoding _geocoding = Geocoding(
    locale: const Locale('kk', 'KZ'),
  );

  final MapController _mapController = MapController();

  // Орал қаласының бастапқы координаттары.
  static const LatLng _defaultLocation =
  LatLng(51.2278, 51.3865);

  late LatLng _selectedLocation;

  String _address = 'Картадан қажетті орынды таңдаңыз';

  bool _loading = false;
  bool _mapReady = false;

  @override
  void initState() {
    super.initState();

    if (widget.initialLatitude != null &&
        widget.initialLongitude != null) {
      _selectedLocation = LatLng(
        widget.initialLatitude!,
        widget.initialLongitude!,
      );

      _address =
          widget.initialAddress ?? 'Таңдалған орын';
    } else {
      _selectedLocation = _defaultLocation;
    }
  }

  // Координаттар бойынша мекенжайды анықтау.
  Future<void> _getAddress(LatLng point) async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _address = 'Мекенжай анықталуда...';
    });

    try {
      final List<Placemark> places =
      await _geocoding.placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );

      if (!mounted) return;

      if (places.isEmpty) {
        setState(() {
          _address = 'Мекенжай табылмады';
        });
        return;
      }

      final Placemark place = places.first;

      final List<String> parts = [
        place.street,
        place.subLocality,
        place.locality,
        place.subAdministrativeArea,
        place.administrativeArea,
      ]
          .whereType<String>()
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();

      setState(() {
        _address = parts.isEmpty
            ? 'Мекенжай табылмады'
            : parts.toSet().join(', ');
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _address = 'Мекенжайды анықтау мүмкін болмады';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // Қазіргі орналасқан жерді анықтау.
  Future<void> _getCurrentLocation() async {
    if (_loading) return;

    try {
      setState(() {
        _loading = true;
      });

      final bool serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception(
          'Телефонның орналасу қызметін қосыңыз.',
        );
      }

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission =
        await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception(
          'Орналасуға рұқсат берілмеді.',
        );
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Орналасуға рұқсат бұғатталған. '
              'Телефон баптауларынан рұқсат беріңіз.',
        );
      }

      final Position position =
      await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      final LatLng point = LatLng(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _selectedLocation = point;
      });

      if (_mapReady) {
        _mapController.move(point, 16);
      }

      await _getAddress(point);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: brown,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // Картадан жаңа нүкте таңдау.
  void _selectLocation(LatLng point) {
    setState(() {
      _selectedLocation = point;
    });

    _getAddress(point);
  }

  // Таңдалған орынды алдыңғы экранға қайтару.
  void _confirmLocation() {
    Navigator.pop(context, {
      'latitude': _selectedLocation.latitude,
      'longitude': _selectedLocation.longitude,
      'address': _address,
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,

      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: brown,
        elevation: 0,
        title: const Text(
          'Орналасқан жер',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [
          // Карта.
          Expanded(
            child: FlutterMap(
              mapController: _mapController,

              options: MapOptions(
                initialCenter: _selectedLocation,
                initialZoom: 14,

                onMapReady: () {
                  _mapReady = true;
                },

                onTap: (tapPosition, point) {
                  _selectLocation(point);
                },
              ),

              children: [
                TileLayer(
                  urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName:
                  'com.example.qamqorlyq_zhobasy',
                ),

                MarkerLayer(
                  markers: [
                    Marker(
                      point: _selectedLocation,
                      width: 55,
                      height: 65,
                      child: const Icon(
                        Icons.location_pin,
                        color: brown,
                        size: 52,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Төменгі ақпарат панелі.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),

            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(25),
              ),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Таңдалған мекенжай',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: brown,
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: Text(
                        _address,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Text(
                  'Ендік: '
                      '${_selectedLocation.latitude.toStringAsFixed(6)}\n'
                      'Бойлық: '
                      '${_selectedLocation.longitude.toStringAsFixed(6)}',

                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 16),

                // Қазіргі орналасқан жер батырмасы.
                OutlinedButton.icon(
                  onPressed: _loading
                      ? null
                      : _getCurrentLocation,

                  icon: const Icon(Icons.my_location),

                  label: const Text(
                    'Менің орналасқан жерім',
                  ),

                  style: OutlinedButton.styleFrom(
                    foregroundColor: brown,
                    minimumSize:
                    const Size(double.infinity, 48),
                    side: const BorderSide(
                      color: brown,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Орынды растау батырмасы.
                ElevatedButton(
                  onPressed: _loading
                      ? null
                      : _confirmLocation,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: brown,
                    foregroundColor: Colors.white,
                    minimumSize:
                    const Size(double.infinity, 52),

                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(15),
                    ),
                  ),

                  child: _loading
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Text(
                    'Осы орынды таңдау',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                const Center(
                  child: Text(
                    '© OpenStreetMap contributors',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}