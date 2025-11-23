import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RoutesListScreen extends StatefulWidget {
  const RoutesListScreen({super.key});

  @override
  State<RoutesListScreen> createState() => _RoutesListScreenState();
}

class _RoutesListScreenState extends State<RoutesListScreen> {
  final ApiService _apiService = ApiService();
  List<String> _uniqueRoutes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRoutes();
  }

  Future<void> _loadRoutes() async {
    try {
      final stations = await _apiService.getAllStations();
      final Set<String> routesSet = {};
      
      for (var station in stations) {
        for (var route in station.routes) {
          routesSet.add(route.trim());
        }
      }

      List<String> sortedList = routesSet.toList();

      sortedList.sort((a, b) {
        final RegExp regex = RegExp(r'\d+'); 
        final matchA = regex.firstMatch(a);
        final matchB = regex.firstMatch(b);

        if (matchA != null && matchB != null) {
          final int numA = int.parse(matchA.group(0)!);
          final int numB = int.parse(matchB.group(0)!);
          return numA.compareTo(numB);
        }
        return a.compareTo(b);
      });

      setState(() {
        _uniqueRoutes = sortedList;
        _isLoading = false;
      });
    } catch (e) {
      print("Error cargando rutas: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          "Rutas Disponibles",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF922E42),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF922E42)),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              itemCount: _uniqueRoutes.length,
              itemBuilder: (context, index) {
                final routeName = _uniqueRoutes[index];
                
                return GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(
                      context, 
                      '/route_detail', 
                      arguments: routeName
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: Color(0xFF922E42),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              "${index + 1}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16, // AUMENTADO
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                routeName,
                                style: const TextStyle(
                                  color: Color(0xFF922E42),
                                  fontSize: 20, 
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              
                              const Text(
                                "Ver paradas y mapa >",
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 14, 
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 3. IMAGEN
                        const SizedBox(width: 8),
                        Image.asset(
                          "assets/icons/koox_img_bus.png",
                          width: 85, 
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.directions_bus, 
                              size: 60, 
                              color: Color(0xFF922E42)
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}