import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:remixicon/remixicon.dart';

class MapComponent extends StatelessWidget {
  final LatLng centerPosition;       // 🚩 punto inicial (fijo)
  final LatLng? circlePosition;      // 🔵 posición actual
  final List<LatLng> routePoints;    // 🟢 ruta
  final double? heading;             // 🧭 rumbo
  final double zoom;
  final MapController mapController;

  const MapComponent({
    super.key,
    required this.centerPosition,
    required this.routePoints,
    required this.mapController,
    this.circlePosition,
    this.heading,
    this.zoom = 17,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Expanded(
      // width: size.width,
      // height: size.height*0.,
      child: FlutterMap(
        mapController: mapController,
        options: MapOptions(
          initialCenter: centerPosition,
          initialZoom: zoom,
        ),
        children: [
          /// 🗺️ MAPA BASE
          TileLayer(
            urlTemplate:
                'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.png?key=Iu949PVBg2kXHreWaxSB',
            userAgentPackageName: 'com.example.kings_of_asphalt',
          ),

          /// 🟢 RUTA
          if (routePoints.length > 1)
            PolylineLayer(
              polylines: [
                Polyline(
                  points: routePoints,
                  strokeWidth: 4,
                  color: Colors.blueAccent,
                ),
              ],
            ),

          /// ⭕ CÍRCULO (UBICACIÓN ACTUAL)
          if (circlePosition != null)
            CircleLayer(
              circles: [
                CircleMarker(
                  point: circlePosition!,
                  radius: 15,
                  useRadiusInMeter: true,
                  color: Colors.blue.withOpacity(0.25),
                  borderColor: Colors.blue,
                  borderStrokeWidth: 2,
                ),
              ],
            ),

          /// 📍 MARCADORES
          MarkerLayer(
            markers: [
              /// 🚩 MARCADOR INICIAL (FIJO)
              Marker(
                point: centerPosition,
                width: 40,
                height: 40,
                child: const Icon(
                  RemixIcons.map_pin_fill,
                  color: Colors.green,
                  size: 30,
                ),
              ),

              /// 🧭 MARCADOR ACTUAL ROTADO
              if (circlePosition != null)
                Marker(
                  point: circlePosition!,
                  width: 50,
                  height: 50,
                  child: Transform.rotate(
                    angle: ((heading ?? 0) * 3.1415926535) / 180,
                    child: const Icon(
                      RemixIcons.navigation_fill,
                      color: Colors.red,
                      size: 30,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
