import 'dart:async';
import 'package:flutter/material.dart';
import '../services/geocode_service.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();
  final GeocodeService geocode = GeocodeService();
  final ApiService api = ApiService();

  Timer? _debounce;
  bool isLoading = false;
  bool hasSearched = false;

  List<dynamic> results = [];

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 450), () async {
      if (query.trim().isEmpty) {
        setState(() {
          results = [];
          hasSearched = false;
        });
        return;
      }

      setState(() {
        isLoading = true;
        hasSearched = true;
      });

      final data = await geocode.searchPlaces(query);

      setState(() {
        results = data;
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Buscar destino"),
        backgroundColor: const Color(0xFF922E42),
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF4F4F4),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: "Buscar lugar en Campeche...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: Builder(builder: (_) {
                if (!hasSearched) {
                  return const Center(
                    child: Text("Escribe para iniciar la búsqueda...",
                        style: TextStyle(color: Colors.grey)),
                  );
                }

                if (isLoading) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF922E42)));
                }

                if (results.isEmpty) {
                  return const Center(
                    child: Text("No se encontraron resultados.",
                        style: TextStyle(color: Colors.grey)),
                  );
                }

                return ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (_, index) {
                    final item = results[index];
                    final name = item["display_name"] ?? "Sin nombre";
                    final lat = double.parse(item["lat"]);
                    final lon = double.parse(item["lon"]);

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: const Icon(Icons.place,
                            color: Color(0xFF922E42)),
                        title: Text(name),
                        subtitle: Text("$lat , $lon"),
                        onTap: () async {
                          final startLat = HomeScreen.lastKnownLat;
                          final startLon = HomeScreen.lastKnownLon;

                          final instructions = await api.getInstructions(
                            startLat: startLat,
                            startLon: startLon,
                            endLat: lat,
                            endLon: lon,
                          );

                          if (instructions == null ||
                              instructions["ok"] != true) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text("No se pudo obtener ruta")),
                            );
                            return;
                          }

                          Navigator.pushNamed(
                            context,
                            "/instructions",
                            arguments: instructions,
                          );
                        },
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
