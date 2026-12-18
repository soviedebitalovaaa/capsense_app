import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MeasurementData {
  final int no;
  final double distance; // d (mm)
  final double tau;      // τ (µs)
  final double cap;      // C (pF)
  final String time;

  MeasurementData({
    required this.no,
    required this.distance,
    required this.tau,
    required this.cap,
    required this.time,
  });
}

class AppState extends ChangeNotifier {
  bool isConnected = false;
  String espIp = '192.168.4.1'; // IP default ESP32
  double rRefKohm = 100.0;      // Resistor referensi (kΩ)

  double? currentC;
  double? currentD;
  double? currentTau;

  List<MeasurementData> history = [];
  Timer? _timer;

  // Fungsi untuk menyambungkan ke ESP32
  Future<bool> connectToEsp(String ip) async {
    espIp = ip.trim();
    try {
      final response = await http
          .get(Uri.parse('http://$espIp/data'))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        isConnected = true;
        _processJson(response.body);
        _startPolling();
        notifyListeners();
        return true;
      }
    } catch (_) {
      // Gagal terhubung
    }
    disconnect();
    return false;
  }

  void disconnect() {
    isConnected = false;
    _timer?.cancel();
    notifyListeners();
  }

  void updateResistor(double newR) {
    rRefKohm = newR;
    notifyListeners();
  }

  void _startPolling() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) async {
      try {
        final response = await http
            .get(Uri.parse('http://$espIp/data'))
            .timeout(const Duration(seconds: 2));
        if (response.statusCode == 200) {
          _processJson(response.body);
        } else {
          disconnect();
        }
      } catch (_) {
        disconnect();
      }
    });
  }

  void _processJson(String body) {
    final data = jsonDecode(body);
    currentD = (data['d'] as num).toDouble();
    currentTau = (data['tau'] as num).toDouble();
    // Hitung kapasitansi C (pF) = τ (µs) / R (kΩ) * 1000
    currentC = (currentTau! / rRefKohm) * 1000.0;

    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

    history.add(MeasurementData(
      no: history.length + 1,
      distance: currentD!,
      tau: currentTau!,
      cap: currentC!,
      time: timeStr,
    ));
    notifyListeners();
  }

  void clearData() {
    history.clear();
    notifyListeners();
  }
  bool isMoving = false;
  double selectedTargetD = 5.0; // Pilihan jarak default

  void setSelectedTargetD(double d) {
    selectedTargetD = d;
    notifyListeners();
  }

  // Kirim perintah gerak ke motor stepper NEMA di ESP32
  Future<bool> moveStepperAndMeasure(double targetMm) async {
    if (!isConnected) return false;
    isMoving = true;
    notifyListeners();

    try {
      // Kirim perintah target jarak ke endpoint /move
      final moveRes = await http
          .get(Uri.parse('http://$espIp/move?d=$targetMm'))
          .timeout(const Duration(seconds: 15)); // Waktu lebih lama karena motor bergerak

      if (moveRes.statusCode == 200) {
        // Setelah ESP32 selesai menggerakkan motor & ukur RC, langsung baca data
        final dataRes = await http
            .get(Uri.parse('http://$espIp/data'))
            .timeout(const Duration(seconds: 3));

        if (dataRes.statusCode == 200) {
          _processJson(dataRes.body);
          isMoving = false;
          notifyListeners();
          return true;
        }
      }
    } catch (_) {
      // Gagal komunikasi atau timeout
    }

    isMoving = false;
    notifyListeners();
    return false;
  }
}

// Instance global agar bisa dipakai semua halaman
final appState = AppState();