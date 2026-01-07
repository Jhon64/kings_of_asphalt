import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:remixicon/remixicon.dart';

class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  final MapController _mapController = MapController();
  LatLng? _currentLocation;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Verificar GPS
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) return;

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    final latLng = LatLng(position.latitude, position.longitude);

    setState(() {
      _currentLocation = latLng;
    });

    // Centrar mapa
    _mapController.move(latLng, 16);
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    return Scaffold(
        appBar: AppBar(
            title: Row(
          children: [
            Image.asset(
              'assets/images/logokoa.png',
              fit: BoxFit.contain,
              height: 32,
            ),
            const SizedBox(width: 8),
            Text(
              'Ubicando a los Kings...',
              style:
                  TextStyle(fontWeight: FontWeight.w400, color: Colors.purple),
            ),
          ],
        )),
        body: SizedBox(
          width: size.width,
          height: size.height,
          child: Column(
            children: [
             if(_currentLocation!=null) SizedBox(
                  width: size.width,
                  height: size.height * 0.88,
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: LatLng(
                         _currentLocation?.latitude??0,_currentLocation?.longitude??0 ), // Center the map over London
                      initialZoom: 20.0,
                    ),
                    children: [
                      TileLayer(
                        // Bring your own tiles
                        urlTemplate:
                            'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.png?key=Iu949PVBg2kXHreWaxSB', // For demonstration only
                        userAgentPackageName:
                            'com.example.king_of_asphalt', // Add your app identifier
                        // And many more recommended properties!
                      ),
                      const RichAttributionWidget(
                        attributions: [
                          TextSourceAttribution(
                              '© MapTiler © OpenStreetMap contributors'),
                        ],
                      ),

                      // 📍 MARCADOR DE MI UBICACIÓN
                      if (_currentLocation != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _currentLocation!,
                              width: 50,
                              height: 50,
                              child: const Icon(
                                RemixIcons.map_pin_fill,
                                color: Colors.red,
                                size: 40,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ))
            ],
          ),
        ));
  }
}
