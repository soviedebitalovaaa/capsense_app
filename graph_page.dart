import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'app_state.dart';

class GraphPage extends StatelessWidget {
  const GraphPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final spots = appState.history
            .map((e) => FlSpot(e.distance, e.cap))
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Grafik',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: const Color(0xFF0A4D9C),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: spots.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada data pengukuran.\nSambungkan ke ESP32 terlebih dahulu di menu Pengaturan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : Column(
                    children: [
                      const Text(
                        'Hubungan Kapasitansi terhadap Jarak\n(Metode RC)',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: true),
                            titlesData: const FlTitlesData(
                              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                isCurved: true,
                                color: const Color(0xFF0A4D9C),
                                barWidth: 3,
                                spots: spots,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}