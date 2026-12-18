import 'package:flutter/material.dart';
import 'app_state.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController _ipController;
  late TextEditingController _rController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _ipController = TextEditingController(text: appState.espIp);
    _rController = TextEditingController(text: appState.rRefKohm.toString());
  }

  @override
  void dispose() {
    _ipController.dispose();
    _rController.dispose();
    super.dispose();
  }

  Future<void> _handleConnect() async {
    if (appState.isConnected) {
      appState.disconnect();
      return;
    }
    setState(() => _isLoading = true);
    final ok = await appState.connectToEsp(_ipController.text);
    setState(() => _isLoading = false);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? 'Berhasil terhubung ke ESP32!'
            : 'Gagal terhubung ke ${_ipController.text}. Pastikan Wi-Fi terhubung ke ESP32.'),
        backgroundColor: ok ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final connected = appState.isConnected;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Pengaturan',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: const Color(0xFF0A4D9C),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Koneksi ESP32 & Kalibrasi RC',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ipController,
                      decoration: const InputDecoration(
                        labelText: 'IP Address ESP32',
                        border: OutlineInputBorder(),
                        hintText: '192.168.4.1',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: connected ? Colors.red : const Color(0xFF0A4D9C),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _isLoading ? null : _handleConnect,
                    child: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(connected ? 'Putuskan' : 'Sambungkan'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _rController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Resistor Referensi (kΩ)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) {
                  final parsed = double.tryParse(val);
                  if (parsed != null && parsed > 0) {
                    appState.updateResistor(parsed);
                  }
                },
              ),
              const SizedBox(height: 24),
              const Divider(),
              const ListTile(title: Text('Versi Aplikasi'), trailing: Text('1.0.0')),
              const ListTile(title: Text('Metode Baca'), trailing: Text('RC Circuit (ESP32)')),
              ListTile(
                title: const Text('Status'),
                trailing: Text(
                  connected ? 'Terhubung' : 'Terputus',
                  style: TextStyle(
                    color: connected ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}