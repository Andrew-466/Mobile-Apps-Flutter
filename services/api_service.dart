import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "https://your-api.com";

  // AMBIL SALDO DIGITAL WALLET / BANK
  static Future<double> getSaldo() async {
    final res = await http.get(Uri.parse("$baseUrl/saldo"));
    if (res.statusCode == 200) {
      return jsonDecode(res.body)["saldo"] * 1.0;
    }
    throw Exception("Gagal mengambil saldo");
  }

  // AMBIL RIWAYAT TRANSAKSI
  static Future<List<dynamic>> getTransaksi() async {
    final res = await http.get(Uri.parse("$baseUrl/transaksi"));
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    throw Exception("Gagal mengambil transaksi");
  }

  // TAMBAH TRANSAKSI (Pemasukan/Pengeluaran)
  static Future<bool> tambahTransaksi(Map data) async {
    final res = await http.post(
      Uri.parse("$baseUrl/transaksi"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    return res.statusCode == 200 || res.statusCode == 201;
  }
}
