import 'package:flutter/material.dart';

class InstructionsScreen extends StatelessWidget {
  final Map<String, dynamic> instructionsData;

  const InstructionsScreen({
    super.key,
    required this.instructionsData,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> steps = instructionsData["instructions"] ?? [];
    final startStop = instructionsData["start_stop"];
    final endStop = instructionsData["end_stop"];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      appBar: AppBar(
        title: const Text("Instrucciones"),
        backgroundColor: const Color(0xFF922E42),
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =========================
              //        TÍTULO
              // =========================
              const Text(
                "Cómo llegar a tu destino",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),

              const SizedBox(height: 12),

              // =========================
              //      DESTINO
              // =========================
              Text(
                "Destino: ${endStop["stop_name"]}",
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 20),

              // =========================
              //    LISTA DE PASOS
              // =========================
              Expanded(
                child: ListView.builder(
                  itemCount: steps.length,
                  itemBuilder: (context, index) {
                    final step = steps[index];

                    final String origin = step["from_stop"]["stop_name"];
                    final String destination = step["to_stop"]["stop_name"];
                    final String bus = step["bus"];

                    return _buildInstructionCard(
                      index: index + 1,
                      origin: origin,
                      destination: destination,
                      bus: bus,
                    );
                  },
                ),
              ),

              // =========================
              //     BOTÓN VER MAPA
              // =========================
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      "/route_map",
                      arguments: instructionsData,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B0F2F),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    "Ver mapa",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ====================================================
  //     TARJETA CON LA INSTRUCCIÓN COMPLETA
  // ====================================================
  Widget _buildInstructionCard({
    required int index,
    required String origin,
    required String destination,
    required String bus,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // NÚMERO DEL PASO
          CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFF922E42),
            child: Text(
              "$index",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(width: 14),

          // DESCRIPCIÓN DEL PASO
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Desde: $origin",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  "Toma el camión:",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                  ),
                ),

                Text(
                  bus,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF922E42),
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "Bájate en: $destination",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),
          SizedBox(
            width: 110,
            child: Image.asset("assets/icons/koox_img_bus.png"),
          ),
        ],
      ),
    );
  }
}
