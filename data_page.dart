import 'package:flutter/material.dart';
import 'app_state.dart';
import 'manual_calc_page.dart';

class DataPage extends StatelessWidget {
  const DataPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final dataList = appState.history;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Data Pengukuran',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: const Color(0xFF0A4D9C),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.white),
                tooltip: 'Hapus Semua Data',
                onPressed: dataList.isEmpty ? null : () => appState.clearData(),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                if (dataList.isEmpty)
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Tabel masih kosong.\nData akan muncul otomatis saat ESP32 terhubung.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(Colors.blue.shade50),
                          columns: const [
                            DataColumn(label: Text('No')),
                            DataColumn(label: Text('Jarak\n(mm)')),
                            DataColumn(label: Text('τ\n(µs)')),
                            DataColumn(label: Text('C\n(pF)')),
                            DataColumn(label: Text('Waktu')),
                          ],
                          rows: dataList.map((item) {
                            return DataRow(cells: [
                              DataCell(Text('${item.no}')),
                              DataCell(Text(item.distance.toStringAsFixed(1))),
                              DataCell(Text(item.tau.toStringAsFixed(2))),
                              DataCell(Text(item.cap.toStringAsFixed(1))),
                              DataCell(Text(item.time)),
                            ]);
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A4D9C),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.calculate),
                    label: const Text('Lihat Perhitungan Manual (C = τ / R)'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ManualCalcPage()),
                      );
                    },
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