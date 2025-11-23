import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/bus_station.dart';

class ApiService {
  static const String baseUrl = 'https://koox-api.vercel.app';

  // -------------------------------
  // GET /paradas
  // -------------------------------
  Future<List<BusStation>> getAllStations() async {
    try {
      final url = Uri.parse('$baseUrl/paradas');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['ok'] == true && jsonResponse['body'] is List) {
          return (jsonResponse['body'] as List)
              .map((e) => BusStation.fromJson(e))
              .toList();
        }
      }
      return [];
    } catch (e) {
      print('ERROR getAllStations(): $e');
      return [];
    }
  }

  // -------------------------------
  // GET /paradas/:id
  // -------------------------------
  Future<BusStation?> getStationById(int id) async {
    try {
      final url = Uri.parse('$baseUrl/paradas/$id');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['ok'] == true && jsonResponse['body'] != null) {
          return BusStation.fromJson(jsonResponse['body']);
        }
      }
      return null;
    } catch (e) {
      print('ERROR getStationById(): $e');
      return null;
    }
  }

  // ---------------------------------------
  // GET /paradas/bus/<name>
  // ---------------------------------------
  Future<List<BusStation>> getStationsByRoute(String busName) async {
    try {
      final url = Uri.parse('$baseUrl/paradas/bus/$busName');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['ok'] == true && jsonResponse['body'] is List) {
          return (jsonResponse['body'] as List)
              .map((e) => BusStation.fromJson(e))
              .toList();
        }
      }

      return [];
    } catch (e) {
      print("ERROR getStationsByRoute(): $e");
      return [];
    }
  }

  // ---------------------------------------
  // GET /paradas/cercana?latitude=&longitude=
  // ---------------------------------------
  Future<Map<String, dynamic>?> getClosestStation(double lat, double lon) async {
    try {
      print("Obteniendo paradero más cercano LAT=$lat, LON=$lon");
      final url = Uri.parse('$baseUrl/paradas/cercana?latitude=$lat&longitude=$lon');
      final response = await http.get(url);
      print("Status: ${response.statusCode}");
      print("Raw response: ${response.body}");
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }

      return null;
    } catch (e) {
      print("ERROR getClosestStation(): $e");
      return null;
    }
  }

  // ---------------------------------------
  // GET /instrucciones?inicio=lat,lon&destino=lat,lon
  // ---------------------------------------
  Future<Map<String, dynamic>?> getInstructions({
    required double startLat,
    required double startLon,
    required double endLat,
    required double endLon,
  }) async {
    try {
      final url = Uri.parse(
        "$baseUrl/instrucciones?inicio=$startLat,$startLon&destino=$endLat,$endLon",
      );

      print("Requesting instructions: $url");

      final response = await http.get(url);

      print("Status: ${response.statusCode}");
      print("Raw response: ${response.body}");

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'ok': false,
          'message': 'Error del servidor: ${response.statusCode}'
        };
      }
    } catch (e) {
      print("ERROR getInstructions(): $e");
      return {'ok': false, 'message': 'Error al conectar con la API'};
    }
  }
}
