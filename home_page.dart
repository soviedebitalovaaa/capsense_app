import 'package:flutter/material.dart';
import 'app_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final connected = appState.isConnected;
        final cText = connected && appState.currentC != null
            ? '${appState.currentC!.toStringAsFixed(1)} pF'
            : '-- pF';
        final dText = connected && appState.currentD != null
            ? '${appState.currentD!.toStringAsFixed(1)} mm'
            : '-- mm';
        final tauText = connected && appState.currentTau != null
            ? '${appState.currentTau!.toStringAsFixed(2)} µs'
            : '-- µs';

        return Scaffold(
          appBar: AppBar(
            title: const Text('Capacitor Monitor',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: const Color(0xFF0A4D9C),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Status Badge Dinamis
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: connected ? Colors.green.shade100 : Colors.red.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      connected ? Icons.check_circle : Icons.cancel,
                      color: connected ? Colors.green : Colors.red,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      connected
                          ? 'Terhubung ke ESP32 (${appState.espIp})'
                          : 'Belum Terhubung ke ESP32',
                      style: TextStyle(
                        color: connected ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildInfoCard('Kapasitansi (C)', cText, Icons.electrical_services),
              const SizedBox(height: 12),
              _buildInfoCard('Jarak Antar Keping (d)', dText, Icons.straighten),
              const SizedBox(height: 12),
              Card(
                elevation: 2,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Parameter Rangkaian RC',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Resistor (R) = ${appState.rRefKohm} kΩ'),
                          Text('Waktu (τ) = $tauText',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const SizedBox(height: 12),
              // Panel Kontrol Jarak Motor Stepper
              Card(
                elevation: 2,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Atur Jarak Plat (Motor Stepper NEMA)',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const Divider(),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<double>(
                              value: appState.selectedTargetD,
                              decoration: const InputDecoration(
                                labelText: 'Pilih Jarak (mm)',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              ),
                              items: const [5.0, 10.0, 15.0, 20.0, 25.0]
                                  .map((d) => DropdownMenuItem(
                                        value: d,
                                        child: Text('${d.toInt()} mm'),
                                      ))
                                  .toList(),
                              onChanged: appState.isMoving
                                  ? null
                                  : (val) {
                                      if (val != null) {
                                        appState.setSelectedTargetD(val);
                                      }
                                    },
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0A4D9C),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                            ),
                            onPressed: (!connected || appState.isMoving)
                                ? null
                                : () async {
                                    final ok = await appState.moveStepperAndMeasure(
                                      appState.selectedTargetD,
                                    );
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(ok
                                            ? 'Plat bergerak ke ${appState.selectedTargetD.toInt()} mm & data RC terbaca!'
                                            : 'Gagal menggerakkan motor. Cek koneksi ESP32.'),
                                        backgroundColor: ok ? Colors.green : Colors.red,
                                      ),
                                    );
                                  },
                            icon: appState.isMoving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Icon(Icons.play_arrow),
                            label: Text(appState.isMoving ? 'Proses...' : 'Gerakkan'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Card(
                elevation: 2,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Status Sistem',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      _statusRow('Wi-Fi / Koneksi', connected ? 'Terhubung' : 'Terputus', connected),
                      _statusRow('ESP32', connected ? 'Aktif' : 'Menunggu', connected),
                      _statusRow('Rangkaian RC', connected ? 'Membaca' : 'Siaga', connected),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Card(
      elevation: 2,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: const Color(0xFF0A4D9C),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, color: Colors.black54)),
                Text(value,
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0A2A5E))),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _statusRow(String label, String status, bool ok) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(status,
              style: TextStyle(
                  color: ok ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}