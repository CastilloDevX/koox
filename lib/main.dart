import 'package:flutter/material.dart';
import 'views/home_screen.dart';
import 'views/search_screen.dart';
import 'views/instructions_screen.dart';
import 'views/view_route_screen.dart';
import 'views/routes_list_screen.dart';
import 'views/route_detail_screen.dart';

void main() {
  runApp(const KooxApp());
}

class KooxApp extends StatelessWidget {
  const KooxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "KO'OX Campeche",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFDC2626),
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFDC2626),
          primary: const Color(0xFFDC2626),
        ),
      ),

      home: const HomeScreen(),

      routes: {
        "/search": (context) => const SearchScreen(),
        
        "/routes_list": (context) => const RoutesListScreen(),

        "/route_map": (context) {
          final args = ModalRoute.of(context)!.settings.arguments
              as Map<String, dynamic>;
          return ViewRouteScreen(instructionsData: args);
        },
      },

      onGenerateRoute: (settings) {
        if (settings.name == "/instructions") {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (_) => InstructionsScreen(instructionsData: args),
          );
        }

        if (settings.name == "/route_detail") {
          final routeName = settings.arguments as String; 
          return MaterialPageRoute(
            builder: (_) => RouteDetailScreen(routeName: routeName),
          );
        }

        return null;
      },
    );
  }
}