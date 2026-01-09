import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:kings_of_asphalt/services/compass_service.dart';
import 'package:latlong2/latlong.dart';

import 'package:kings_of_asphalt/ui/components/map/map.dart';

class MapaPersonalizado extends StatefulWidget {
  final bool? rotateMap;
  final bool? followMode;
  final bool? drivingMode;
  final bool? audioMode;
  const MapaPersonalizado(
      {super.key,
      this.rotateMap = false,
      this.followMode = false,
      this.audioMode = false,
      this.drivingMode = false});
  @override
  State<MapaPersonalizado> createState() => _MapaPersonalizadoState();
}

class _MapaPersonalizadoState extends State<MapaPersonalizado> {
  StreamSubscription<Position>? _positionStream;
  final FlutterTts _tts = FlutterTts();
  LatLng? _initialPosition; // 🚩 punto inicial (fijo)
  LatLng? _currentPosition; // 🔵 posición actual
  double? _heading;

  late StreamSubscription<double> _compassSub;
  double? _deviceHeading;

  final List<LatLng> _routePoints = []; // 🟢 ruta
  final MapController _mapController = MapController();

  double? _lastHeading;
  String? _turnInstruction;
  DateTime? _lastTurnTime;

  @override
  void initState() {
    super.initState();
    _tts.setLanguage("es-ES");
    _tts.setSpeechRate(0.45);
    _tts.setVolume(1.0);
    _tts.setPitch(1.0);

    final compass = CompassService();

    _compassSub = compass.headingStream.listen((heading) {
      setState(() {
        _deviceHeading = heading;
      });
    });

    _initLocation();
  }

  double _calculateZoom(double speed) {
    if (speed > 25) return 18.5;
    if (speed > 10) return 18;
    if (speed > 3) return 17.5;
    return 17;
  }

  void _detectTurn(double? heading) async {
    if (heading == null) return;

    if (_lastHeading == null) {
      _lastHeading = heading;
      return;
    }

    final diff = (heading - _lastHeading!).abs();

    // anti-spam
    if (_lastTurnTime != null &&
        DateTime.now().difference(_lastTurnTime!) <
            const Duration(seconds: 4)) {
      _lastHeading = heading;
      return;
    }

    if (diff > 30 && diff < 100) {
      if (heading > _lastHeading!) {
        _turnInstruction = "Gira a la derecha";
      } else {
        _turnInstruction = "Gira a la izquierda";
      }
    }

    if (diff >= 150) {
      _turnInstruction = "Realiza un giro en U";
    }

    if (_turnInstruction != null && widget.audioMode == true) {
      _lastTurnTime = DateTime.now();
      await _tts.speak(_turnInstruction!);
    }

    _lastHeading = heading;
  }

  Future<void> _initLocation() async {
    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) return;

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5, // metros
      ),
    ).listen((position) {
      final latLng = LatLng(position.latitude, position.longitude);

      setState(() {
        _initialPosition ??= latLng;
        _currentPosition = latLng;

        // 🧠 filtro simple (evita puntos repetidos)
        if (_routePoints.isEmpty ||
            Distance().as(
                  LengthUnit.Meter,
                  _routePoints.last,
                  latLng,
                ) >
                3) {
          _routePoints.add(latLng);
        }

        _heading = position.heading > 0 ? position.heading : _deviceHeading;
        _detectTurn(_heading);
      });

      if (widget.drivingMode == true) {
        _mapController.move(latLng, _calculateZoom(position.speed));

        if (_heading != null) {
          _mapController.rotate(-_heading!);
        }
      }

      if (widget.followMode == true) {
        _mapController.move(latLng, 17);
        if (widget.rotateMap == true && _heading != null) {
          _mapController.rotate(-_heading!);
        }
      }
    });
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _compassSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_initialPosition == null || _currentPosition == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(
      children: [
        MapComponent(
          mapController: _mapController,
          centerPosition: _initialPosition!, // 🚩 FIJO
          circlePosition: _currentPosition, // 🔵 MÓVIL
          heading: _heading,
          routePoints: _routePoints,
          zoom: 17,
        ),
        if (_turnInstruction != null)
          Positioned(
            top: 60,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _turnInstruction!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
