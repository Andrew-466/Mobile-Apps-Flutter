import 'package:flutter/material.dart';
import 'services/api_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finance Tracker',
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.lightBlueAccent,
        colorScheme: const ColorScheme.dark().copyWith(
          secondary: Colors.lightBlueAccent,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double saldoBank = 0;
  List transaksi = [];

  final TextEditingController nominalCtrl = TextEditingController();
  final TextEditingController catatanCtrl = TextEditingController();

  int currentTab = 0; // 0 = pemasukan, 1 = pengeluaran
  String jenis = "Pemasukan";

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // =====================================================
  // LOAD SALDO + TRANSAKSI
  // =====================================================
  Future<void> loadData() async {
    setState(() => loading = true);

    try {
      saldoBank = await ApiService.getSaldo();
      transaksi = await ApiService.getTransaksi();
    } catch (e) {
      debugPrint("Error: $e");
    }

    setState(() => loading = false);
  }

  // =====================================================
  // TAMBAH TRANSAKSI
  // =====================================================
  Future<void> tambahTransaksi() async {
    final nominal = double.tryParse(nominalCtrl.text) ?? 0;
    if (nominal <= 0) return;

    final data = {
      "nominal": nominal,
      "catatan": catatanCtrl.text,
      "jenis": jenis,
      "tanggal": DateTime.now().toIso8601String(),
    };

    final sukses = await ApiService.tambahTransaksi(data);

    if (sukses) {
      await loadData();
      nominalCtrl.clear();
      catatanCtrl.clear();
    }
  }

  // =====================================================
  // UI
  // =====================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Finance Tracker",
          style: TextStyle(
            color: Colors.lightBlueAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.lightBlue),
            )
          : Padding(
              padding: const EdgeInsets.all(18.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Saldo di atas
                    _softCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Saldo",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Rp ${saldoBank.toStringAsFixed(0)}",
                            style: const TextStyle(
                              color: Colors.lightBlueAccent,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Tab Pemasukan / Pengeluaran
                    Row(
                      children: [
                        _tabButton("Pemasukan", 0),
                        const SizedBox(width: 10),
                        _tabButton("Pengeluaran", 1),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Input Nominal
                    _inputField(nominalCtrl, "Nominal"),
                    const SizedBox(height: 12),

                    // Input Catatan
                    _inputField(catatanCtrl, "Catatan"),

                    const SizedBox(height: 16),

                    // Button Tambah
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: tambahTransaksi,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightBlueAccent,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          "Tambahkan",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Riwayat
                    Text(
                      "Riwayat ${currentTab == 0 ? "Pemasukan" : "Pengeluaran"}",
                      style: const TextStyle(fontSize: 18),
                    ),

                    const SizedBox(height: 10),

                    ...transaksi
                        .where(
                          (t) =>
                              t["jenis"] ==
                              (currentTab == 0 ? "Pemasukan" : "Pengeluaran"),
                        )
                        .toList()
                        .reversed
                        .map((t) {
                          return _softCard(
                            child: ListTile(
                              title: Text(
                                "${t['jenis']} - Rp ${t['nominal']}",
                                style: const TextStyle(color: Colors.white),
                              ),
                              subtitle: Text(
                                t['catatan'],
                                style: const TextStyle(color: Colors.white60),
                              ),
                            ),
                          );
                        }),
                  ],
                ),
              ),
            ),
    );
  }

  // =====================================================
  // WIDGETS
  // =====================================================

  Widget _tabButton(String label, int index) {
    final bool active = currentTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            currentTab = index;
            jenis = index == 0 ? "Pemasukan" : "Pengeluaran";
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: active
                ? Colors.lightBlueAccent.withValues(alpha: 0.20)
                : Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? Colors.lightBlueAccent : Colors.white24,
              width: 1.3,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.lightBlueAccent : Colors.white54,
              fontSize: 15,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField(TextEditingController ctrl, String hint) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: ctrl,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: InputBorder.none,
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white38),
        ),
      ),
    );
  }

  Widget _softCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.lightBlueAccent.withValues(alpha: 0.15),
            blurRadius: 22,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
