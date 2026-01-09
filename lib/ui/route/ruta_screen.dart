import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'package:kings_of_asphalt/ui/components/map/mapa_personalizado.dart';
import 'package:latlong2/latlong.dart';

class RutaScreen extends StatefulWidget {
  const RutaScreen({super.key});

  @override
  State<RutaScreen> createState() => _RutaScreenState();
}

class _RutaScreenState extends State<RutaScreen> {
  LatLng? _currentLocation;
  Position? lastPosition;
  StreamSubscription<Position>? positionStream;
  bool _rotateMap = false;
  bool _followMode = false;
  bool _drivingMode = false;
  bool _audioMode = false;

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
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return SafeArea(
      child: Scaffold(
          body: SizedBox(
              child: Column(
        children: [
          SizedBox(
            height: size.height * 0.835,
            child: Stack(
              children: [
                /*  Container(
                  alignment: Alignment.center,
                  child: (_currentLocation != null)
                      ? MapComponent(currentLocation: _currentLocation)
                      : Center(child: Text("Activar servicio de ubicación")),
                ), */

                // SensorGPS(),
                MapaPersonalizado(
                  rotateMap: _rotateMap,
                  audioMode: _audioMode,
                  drivingMode: _drivingMode,
                  followMode: _followMode,
                ),
                Positioned(
                    top: 0.0,
                    left: 0,
                    child: Container(
                      padding: EdgeInsets.only(left: 8.0),
                      alignment: Alignment.centerLeft,
                      width: size.width,
                      height: size.height * 0.06,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Ruta',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 24,
                              fontWeight: FontWeight.w400,
                              shadows: [
                                Shadow(
                                  offset: Offset(0, 1),
                                  blurRadius: 3,
                                  color: Colors.black54,
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _rotateMap = !_rotateMap),
                            child: Container(
                              padding: EdgeInsets.all(5.0),
                              margin: EdgeInsets.only(right: 8.0),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _rotateMap ? Colors.green : Colors.grey,
                              ),
                              child: Icon(
                                _rotateMap ? Icons.explore : Icons.explore_off,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _followMode = !_followMode),
                            child: Container(
                              padding: EdgeInsets.all(5.0),
                              margin: EdgeInsets.only(right: 8.0),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _followMode ? Colors.green : Colors.grey,
                              ),
                              child: Icon(
                                _followMode ? Icons.my_location : Icons.explore,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _audioMode = !_audioMode),
                            child: Container(
                              padding: EdgeInsets.all(5.0),
                              margin: EdgeInsets.only(right: 8.0),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _audioMode ? Colors.green : Colors.grey,
                              ),
                              child: Icon(
                                _audioMode ? Icons.volume_up : Icons.volume_off,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _drivingMode = !_drivingMode),
                            child: Container(
                              padding: EdgeInsets.all(5.0),
                              margin: EdgeInsets.only(right: 8.0),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    _drivingMode ? Colors.green : Colors.grey,
                              ),
                              child: Icon(
                                Icons.directions_car,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              print("Agregar nueva ruta");
                            },
                            child: Container(
                              padding: EdgeInsets.all(5.0),
                              margin: EdgeInsets.only(right: 8.0),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.blue,
                              ),
                              child: Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ))),
    );
  }
}
