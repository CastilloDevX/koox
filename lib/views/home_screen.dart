import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static double lastKnownLat = 0;
  static double lastKnownLon = 0;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool loading = true;
  LatLng? currentPosition;

  final MapController _mapController = MapController();
  final ApiService api = ApiService();

  Map<String, dynamic>? closestStop;

  @override
  void initState() {
    super.initState();
    initLocation();
  }

  Future<void> initLocation() async {
    if (kIsWeb) {
      await _initWebLocation();
    } else {
      await _initMobileOrDesktopLocation();
    }

    if (currentPosition != null) {
      HomeScreen.lastKnownLat = currentPosition!.latitude;
      HomeScreen.lastKnownLon = currentPosition!.longitude;
      await fetchClosestStop();
    }

    setState(() => loading = false);
  }

  Future<void> _initWebLocation() async {
    try {
      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      ).timeout(const Duration(seconds: 5));
      setState(() {
        currentPosition = LatLng(pos.latitude, pos.longitude);
      });
    } catch (_) {
      setState(() {
        currentPosition = const LatLng(19.845, -90.525);
      });
    }
  }

  Future<void> _initMobileOrDesktopLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        currentPosition = const LatLng(19.845, -90.525);
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() {
        currentPosition = const LatLng(19.845, -90.525);
      });
      return;
    }

    Position pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    setState(() {
      currentPosition = LatLng(pos.latitude, pos.longitude);
    });
  }

  Future<void> fetchClosestStop() async {
    if (currentPosition == null) return;

    final result = await api.getClosestStation(
      currentPosition!.latitude,
      currentPosition!.longitude,
    );

    if (result != null && result["ok"] == true) {
      setState(() => closestStop = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading || currentPosition == null) {
      return Scaffold(
        body: const Center(
          child: CircularProgressIndicator(color: Colors.black),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: currentPosition!,
              initialZoom: 16,
            ),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: "com.koox.app",
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    width: 50,
                    height: 50,
                    point: currentPosition!,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                ],
              ),
            ],
          ),

          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 8,
                    color: Colors.black26,
                  )
                ],
              ),
              child: Row(
                children: [
                  Image.asset("assets/icons/koox_img_bus.png",
                      width: 50, height: 50,
                      errorBuilder: (context, error, stackTrace) => 
                        const Icon(Icons.directions_bus, size: 50, color: Colors.red),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Paradero más cercano",
                        style: TextStyle(color: Colors.black54, fontSize: 14),
                      ),
                      Text(
                        closestStop?["body"]["stop_name"] ?? "Buscando...",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
              decoration: const BoxDecoration(
                color: Color(0xFF922E42),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "¿A dónde quieres ir?",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, "/search");
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF7A7A7A),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        "Buscar paradero o destino",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (currentPosition != null) {
                          _mapController.move(currentPosition!, 16);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC2425C),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.my_location),
                      label: const Text("Ubicación Actual"),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            right: 20, 
            bottom: 210, 
            child: FloatingActionButton(
              backgroundColor: const Color(0xFF922E42),
              child: const Icon(Icons.directions_bus, color: Colors.white, size: 28),
              onPressed: () {
                Navigator.pushNamed(context, '/routes_list');
              },
            ),
          ),
        ],
      ),
    );
  }
}