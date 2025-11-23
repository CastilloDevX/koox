import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class ViewRouteScreen extends StatelessWidget {
  final Map<String, dynamic> instructionsData;

  const ViewRouteScreen({
    super.key,
    required this.instructionsData,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> steps = instructionsData["instructions"] ?? [];

    // -----------------------------------------------------
    // 1. Convertir pasos en lista ordenada de puntos LatLng
    // -----------------------------------------------------
    final List<LatLng> routePoints = [];

    for (var step in steps) {
      final fromLat = step["from_stop"]["latitude"];
      final fromLon = step["from_stop"]["longitude"];
      final toLat = step["to_stop"]["latitude"];
      final toLon = step["to_stop"]["longitude"];

      final startPoint = LatLng(fromLat, fromLon);
      final endPoint = LatLng(toLat, toLon);

      if (routePoints.isEmpty || routePoints.last != startPoint) {
        routePoints.add(startPoint);
      }
      routePoints.add(endPoint);
    }

    // -----------------------------------------------------
    // 2. Marcadores en color Ko’ox
    // -----------------------------------------------------
    final markers = routePoints
        .map(
          (p) => Marker(
            point: p,
            width: 40,
            height: 40,
            child: const Icon(
              Icons.location_on,
              size: 34,
              color: Color(0xFF922E42), // COLOR KO'OX
            ),
          ),
        )
        .toList();

    // -----------------------------------------------------
    // 3. Calcular centro para centrar el mapa
    // -----------------------------------------------------
    final double avgLat =
        routePoints.map((p) => p.latitude).reduce((a, b) => a + b) /
            routePoints.length;
    final double avgLon =
        routePoints.map((p) => p.longitude).reduce((a, b) => a + b) /
            routePoints.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Ruta en el mapa",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF922E42),
        foregroundColor: Colors.white,
      ),

      // ============================
      //       MAPA COMPLETO
      // ============================
      body: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(avgLat, avgLon),
          initialZoom: 14,
          minZoom: 4,
        ),
        children: [
          TileLayer(
            urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
            userAgentPackageName: "com.koox.app",
          ),

          // ----- POLYLINE CON COLOR KO’OX -----
          PolylineLayer(
            polylines: [
              Polyline(
                points: routePoints,
                strokeWidth: 5,
                color: const Color(0xFF922E42), // COLOR KO'OX
              ),
            ],
          ),

          // ----- MARCADORES -----
          MarkerLayer(markers: markers),
        ],
      ),

      // ============================
      //       BOTÓN VOLVER
      // ============================
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(14),
        child: SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B0F2F),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              "Volver a instrucciones",
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
