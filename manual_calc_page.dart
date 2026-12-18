import 'package:flutter/material.dart';

class ManualCalcPage extends StatelessWidget {
  const ManualCalcPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perhitungan Manual', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0A4D9C),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.white,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rumus Dasar (Metode Rangkaian RC)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Divider(),
                  Center(child: Text('C = τ / R', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold))),
                  SizedBox(height: 10),
                  Text('C = Kapasitansi (Farad)'),
                  Text('τ = Konstanta Waktu Pengisian (Detik)'),
                  Text('R = Resistor Referensi = 100 kΩ (100.000 Ω)'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Langkah Perhitungan Data #1', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const Divider(),
                  const Text('Diketahui:\nτ = 24.87 µs = 24.87 × 10⁻⁶ s\nR = 100 kΩ = 100.000 Ω'),
                  const SizedBox(height: 10),
                  const Text('Perhitungan:\nC = (24.87 × 10⁻⁶ s) / 100.000 Ω\nC = 2.487 × 10⁻¹⁰ F\nC = 248.7 pF'),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(8)),
                    child: const Text('Hasil: 248.7 pF (Sesuai dengan Data #1)', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}