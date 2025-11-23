import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/api_service.dart';
import '../models/bus_station.dart';

class RouteDetailScreen extends StatefulWidget {
  final String routeName;

  const RouteDetailScreen({
    super.key,
    required this.routeName,
  });

  @override
  State<RouteDetailScreen> createState() => _RouteDetailScreenState();
}

class _RouteDetailScreenState extends State<RouteDetailScreen> {
  final ApiService _apiService = ApiService();
  final MapController _mapController = MapController();

  List<BusStation> _routeStops = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStops();
  }

  Future<void> _loadStops() async {
    try {
      final allStations = await _apiService.getAllStations();

      // Filtrar paradas que pertenecen a esta ruta exacta
      final filtered = allStations
          .where((s) => s.routes.contains(widget.routeName))
          .toList();

      setState(() {
        _routeStops = filtered;
        _isLoading = false;
      });

      // Centrar mapa en la primera parada
      if (_routeStops.isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 500), () {
          _mapController.move(
            LatLng(
              _routeStops[0].latitude,
              _routeStops[0].longitude,
            ),
            14,
          );
        });
      }
    } catch (e) {
      print("Error: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.routeName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF922E42),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF922E42),
              ),
            )
          : Column(
              children: [
                // --- MITAD SUPERIOR: MAPA ---
                Expanded(
                  flex: 5,
                  child: FlutterMap(
                    mapController: _mapController,
                    options: const MapOptions(
                      initialCenter: LatLng(19.845, -90.525),
                      initialZoom: 13,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                        userAgentPackageName: "com.koox.app",
                      ),

                      // MARCADORES DE PARADAS (COLOR KO'OX)
                      MarkerLayer(
                        markers: _routeStops.map((stop) {
                          return Marker(
                            point: LatLng(stop.latitude, stop.longitude),
                            width: 40,
                            height: 40,
                            child: const Icon(
                              Icons.location_on,
                              color: Color(0xFF922E42), // Color característico
                              size: 40,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                // --- MITAD INFERIOR: LISTA DE PARADAS ---
                Expanded(
                  flex: 5,
                  child: Container(
                    color: Colors.white,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(15),
                          width: double.infinity,
                          color: Colors.grey[100],
                          child: Text(
                            "Paradas (${_routeStops.length})",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView.separated(
                            itemCount: _routeStops.length,
                            separatorBuilder: (context, index) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final stop = _routeStops[index];
                              return ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFF922E42),
                                  radius: 12,
                                  child: FittedBox(
                                    child: Icon(
                                      Icons.directions_bus,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  stop.name,
                                  style: const TextStyle(fontSize: 14),
                                ),
                                onTap: () {
                                  _mapController.move(
                                    LatLng(stop.latitude, stop.longitude),
                                    16,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
