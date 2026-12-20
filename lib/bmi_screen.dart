import 'package:flutter/material.dart';

enum Gender { lakiLaki, perempuan }

class BMIScreen extends StatefulWidget {
  const BMIScreen({super.key});

  @override
  State<BMIScreen> createState() => _BMIScreenState();
}

class _BMIScreenState extends State<BMIScreen> {
  final _bbController = TextEditingController(); // _ = private
  final _tbController = TextEditingController();

  Gender _gender = Gender.lakiLaki;
  double? _hasilBMI;
  String _keterangan = "Silakan Masukkan Data Anda!";
  Color _warnaHasil = Colors.blueGrey;

  // Batas BMI dibedakan antara laki-laki dan perempuan
  // [batas kurus, batas ideal, batas gemuk]
  static const Map<Gender, List<double>> _batas = {
    Gender.lakiLaki: [20.7, 26.5, 31.2],
    Gender.perempuan: [19.1, 25.9, 32.3],
  };

  static const Map<Gender, List<String>> _rentang = {
    Gender.lakiLaki: [
      'Kurus : < 20.7',
      'Ideal : 20.7 - 26.4',
      'Gemuk : 26.5 - 31.1',
      'Obesitas : > 31.1',
    ],
    Gender.perempuan: [
      'Kurus : < 19.1',
      'Ideal : 19.1 - 25.8',
      'Gemuk : 25.9 - 32.2',
      'Obesitas : > 32.2',
    ],
  };

  void _hitungBMI() {
    final double bb = double.tryParse(_bbController.text) ?? 0;
    final double tbCm = double.tryParse(_tbController.text) ?? 0;

    setState(() {
      // untuk menampilkan di frontend
      if (bb > 0 && tbCm > 0) {
        final double tbM = tbCm / 100;
        final double hasil = bb / (tbM * tbM);
        final batas = _batas[_gender]!;

        _hasilBMI = hasil;
        if (hasil < batas[0]) {
          _keterangan = "Berat Badan Kurus";
          _warnaHasil = Colors.orange;
        } else if (hasil < batas[1]) {
          _keterangan = "Berat Badan Ideal";
          _warnaHasil = Colors.green;
        } else if (hasil < batas[2]) {
          _keterangan = "Kelebihan Berat Badan";
          _warnaHasil = Colors.deepOrange;
        } else {
          _keterangan = "Obesitas";
          _warnaHasil = Colors.red;
        }
      } else {
        _hasilBMI = null;
        _keterangan = "Data Anda Tidak Valid";
        _warnaHasil = Colors.blueGrey;
      }
    });
  }

  // Mengosongkan TextField dan menghilangkan hasil perhitungan
  void _resetBMI() {
    _bbController.clear();
    _tbController.clear();
    FocusScope.of(context).unfocus(); // tutup keyboard

    setState(() {
      _gender = Gender.lakiLaki;
      _hasilBMI = null;
      _keterangan = "Silakan Masukkan Data Anda!";
      _warnaHasil = Colors.blueGrey;
    });
  }

  @override
  void dispose() {
    // Membersihkan memori atau cache
    _bbController.dispose();
    _tbController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label, IconData icon, String suffix) {
    return InputDecoration(
      labelText: label,
      suffixText: suffix,
      prefixIcon: Icon(icon, color: Colors.blueGrey),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.blueGrey, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey.shade50,
      appBar: AppBar(
        title: const Text(
          'Kalkulator BMI',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 5,
          ),
        ),
        centerTitle: true,
        leading: const Icon(
          Icons.accessibility_rounded,
          color: Colors.white,
        ), // untuk menambahkan icon
        backgroundColor: Colors.blueGrey,
        elevation: 4,
      ),
      body: SafeArea(
        // supaya fleksibel dengan layout hp
        child: SingleChildScrollView(
          // supaya bisa scroll
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ===== KARTU INPUT =====
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Jenis Kelamin',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.blueGrey,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SegmentedButton<Gender>(
                        segments: const [
                          ButtonSegment(
                            value: Gender.lakiLaki,
                            label: Text('Laki-laki'),
                            icon: Icon(Icons.male),
                          ),
                          ButtonSegment(
                            value: Gender.perempuan,
                            label: Text('Perempuan'),
                            icon: Icon(Icons.female),
                          ),
                        ],
                        selected: {_gender},
                        onSelectionChanged: (pilihan) {
                          setState(() {
                            _gender = pilihan.first;
                            // hasil lama dihapus karena batasnya berbeda
                            _hasilBMI = null;
                            _keterangan = "Silakan Masukkan Data Anda!";
                            _warnaHasil = Colors.blueGrey;
                          });
                        },
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _bbController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _inputDecoration(
                          'Berat Badan',
                          Icons.monitor_weight_outlined,
                          'kg',
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _tbController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _inputDecoration(
                          'Tinggi Badan',
                          Icons.height,
                          'cm',
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ===== TOMBOL HITUNG & RESET =====
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _hitungBMI,
                              icon: const Icon(Icons.calculate),
                              label: const Text('Hitung'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueGrey,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _resetBMI,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Reset'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                'Hasil :',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 12),

              // ===== KARTU HASIL =====
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [_warnaHasil, _warnaHasil.withAlpha(180)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(
                      _gender == Gender.lakiLaki ? Icons.male : Icons.female,
                      color: Colors.white,
                      size: 40,
                    ),
                    Text(
                      _gender == Gender.lakiLaki ? 'Laki-laki' : 'Perempuan',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _hasilBMI?.toStringAsFixed(1) ?? "Nilai Kosong",
                      style: const TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _keterangan,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ===== TABEL ACUAN BMI SESUAI JENIS KELAMIN =====
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Acuan BMI ${_gender == Gender.lakiLaki ? "Laki-laki" : "Perempuan"}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.blueGrey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._rentang[_gender]!.map(
                        (teks) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(teks),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}