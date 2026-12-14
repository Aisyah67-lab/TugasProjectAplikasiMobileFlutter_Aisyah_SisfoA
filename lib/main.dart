import 'package:flutter/material.dart';

void main() => runApp(const TokoDonatApp());

// =====================================================
// MODEL DATA
// =====================================================
class Donat {
  String nama;
  String kategori;
  int harga; // harga per PAKET
  int isi; // jumlah donat dalam 1 paket
  int stok; // stok dalam paket
  MaterialColor warna;
  String foto;
  bool favorit;
  List<String> pilihan; // pilihan topping/rasa (pelanggan memilih salah satu)
  String keterangan; // info topping tetap, mis. "Glaze susu + full keju"

  Donat(this.nama, this.kategori, this.harga, this.isi, this.stok, this.warna,
      this.foto,
      {this.pilihan = const [], this.keterangan = '', this.favorit = false});
}

class Adonan {
  String nama;
  int tambahan; // tambahan harga per paket
  Adonan(this.nama, this.tambahan);
}

class ItemKeranjang {
  final Donat donat;
  final Adonan adonan;
  final String? topping;
  int jumlah; // dalam paket

  ItemKeranjang(this.donat, this.adonan, this.topping, this.jumlah);

  int get hargaSatuan => donat.harga + adonan.tambahan;

  int get subtotal => hargaSatuan * jumlah;

  String get detail {
    final bagian = <String>[];
    if (adonan.tambahan > 0 || adonan.nama != 'Biasa') {
      bagian.add('Adonan ${adonan.nama}');
    }
    if (topping != null) bagian.add(topping!);
    return bagian.join(', ');
  }

  String get label => detail.isEmpty ? donat.nama : '${donat.nama} ($detail)';
}

const statusList = ['Diproses', 'Siap Diambil', 'Selesai', 'Dibatalkan'];

class Pesanan {
  final String nomor;
  final String akun; // nama akun pelanggan yang login
  final String nama; // nama pemesan
  final String metode;
  final List<ItemKeranjang> rincian;
  final int total;
  final DateTime waktu;
  String status;

  Pesanan({
    required this.nomor,
    required this.akun,
    required this.nama,
    required this.metode,
    required this.rincian,
    required this.total,
    required this.waktu,
    this.status = 'Diproses',
  });

  List<String> get baris =>
      rincian.map((i) => '${i.label} x${i.jumlah} paket').toList();
}

class HasilVarian {
  final Adonan adonan;
  final String? topping;
  final int jumlah;
  HasilVarian(this.adonan, this.topping, this.jumlah);
}

class HasilBayar {
  final String nama;
  final String metode;
  HasilBayar(this.nama, this.metode);
}

class MetodeBayar {
  final String nama;
  final String keterangan;
  final IconData ikon;
  const MetodeBayar(this.nama, this.keterangan, this.ikon);
}

const daftarMetode = [
  MetodeBayar('Tunai', 'Bayar langsung di kasir', Icons.payments),
  MetodeBayar('QRIS', 'Scan kode QR', Icons.qr_code_2),
  MetodeBayar('Transfer Bank', 'Virtual account', Icons.account_balance),
  MetodeBayar('E-Wallet', 'DANA / OVO / GoPay', Icons.account_balance_wallet),
];

// =====================================================
// DATA BERSAMA (dipakai Pelanggan dan Admin)
// =====================================================
const _toppingGlaze = ['Kacang', 'Almond', 'Meises', 'Biskuit'];

class Toko extends ChangeNotifier {
  // Menu sesuai daftar harga. Ubah di sini atau lewat halaman Admin.
  final List<Donat> donat = [
    Donat(
      'Glaze Tiramisu', 'Glaze', 12000, 3, 10, Colors.brown,
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTzZ6WS8IqUxMop82Qise6s4TaiyKmMuQtMvjpikS-kow&s=10',
      pilihan: _toppingGlaze,
      favorit: true,
    ),
    Donat(
      'Glaze Strawberry', 'Glaze', 12000, 3, 10, Colors.pink,
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ89W5Pa7-vGiw7lMVT8XTih6z14gH468CpEOq3e8sOUA&s=10',
      pilihan: _toppingGlaze,
    ),
    Donat('Glaze Taro', 'Glaze', 12000, 3, 10, Colors.deepPurple, '',
        pilihan: _toppingGlaze),
    Donat(
      'Glaze Matcha', 'Glaze', 12000, 3, 10, Colors.green,
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTcVODjpRiWvYxUsSN1hzg7KBLnA6t1Vo6sPtdELqzyrA&s=10',
      pilihan: _toppingGlaze,
    ),
    Donat(
      'Glaze Coklat', 'Glaze', 12000, 3, 10, Colors.brown,
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQC-TQ3ZSZeQ6wE-GgtKKVFfVbePo6zAW86XnPOKzHGfg&s=10',
      pilihan: _toppingGlaze,
    ),
    Donat('Glaze Red Velvet', 'Glaze', 12000, 3, 10, Colors.red, '',
        pilihan: _toppingGlaze),
    Donat('Glaze Blueberry', 'Glaze', 12000, 3, 10, Colors.blue, '',
        pilihan: _toppingGlaze),
    Donat('Susu Dancow', 'Susu', 12000, 3, 10, Colors.blueGrey, '',
        pilihan: ['Dancow Vanilla', 'Dancow Coklat']),
    Donat(
      'Donat Keju', 'Gurih', 12000, 3, 10, Colors.amber,
      'https://cdn.shopify.com/s/files/1/0615/1939/7055/files/11.-keju.jpg?v=1735539525',
      keterangan: 'Glaze susu + full keju',
    ),
    Donat(
      'Gula Dusting', 'Dusting', 10000, 4, 10, Colors.purple,
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSEZj8hjdVpGMq1kZBMIVQEcWKP9zDEeQq6xzoZtyh18w&s=10',
      pilihan: ['Melon', 'Strawberry', 'Matcha', 'Taro', 'Gula'],
    ),
    Donat('Donat Abon', 'Gurih', 12000, 3, 10, Colors.deepOrange, '',
        keterangan: 'Mayonaise + full abon'),
    Donat('Blueband Meises', 'Meises', 10000, 4, 10, Colors.orange, '',
        pilihan: ['Coklat', 'Unicorn']),
  ];

  final List<Adonan> adonan = [
    Adonan('Biasa', 0),
    Adonan('Labu', 1000),
    Adonan('Kentang', 1000),
  ];

  final List<Pesanan> pesanan = [];
  int _urut = 1000;

  void refresh() => notifyListeners();

  void toggleFavorit(Donat d) {
    d.favorit = !d.favorit;
    notifyListeners();
  }

  void tambahDonat(Donat d) {
    donat.add(d);
    notifyListeners();
  }

  void hapusDonat(Donat d) {
    donat.remove(d);
    notifyListeners();
  }

  void tambahAdonan(Adonan a) {
    adonan.add(a);
    notifyListeners();
  }

  void hapusAdonan(Adonan a) {
    adonan.remove(a);
    notifyListeners();
  }

  Pesanan buatPesanan({
    required String akun,
    required String nama,
    required List<ItemKeranjang> rincian,
    required int total,
    required String metode,
  }) {
    _urut++;
    for (final i in rincian) {
      i.donat.stok -= i.jumlah;
    }
    final p = Pesanan(
      nomor: 'DN-$_urut',
      akun: akun,
      nama: nama,
      metode: metode,
      rincian: rincian,
      total: total,
      waktu: DateTime.now(),
    );
    pesanan.insert(0, p);
    notifyListeners();
    return p;
  }

  void ubahStatus(Pesanan p, String baru) {
    if (p.status == 'Selesai' || p.status == 'Dibatalkan') return;
    if (baru == 'Dibatalkan') {
      for (final i in p.rincian) {
        i.donat.stok += i.jumlah; // kembalikan stok
      }
    }
    p.status = baru;
    notifyListeners();
  }
}

final Toko toko = Toko();

// =====================================================
// FUNGSI BANTU
// =====================================================
String rupiah(int angka) {
  final teks = angka.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => '.',
      );
  return 'Rp $teks';
}

String dua(int n) => n.toString().padLeft(2, '0');

String formatWaktu(DateTime w) =>
    '${dua(w.day)}/${dua(w.month)}/${w.year} ${dua(w.hour)}:${dua(w.minute)}';

MaterialColor warnaStatus(String s) {
  switch (s) {
    case 'Diproses':
      return Colors.orange;
    case 'Siap Diambil':
      return Colors.blue;
    case 'Selesai':
      return Colors.green;
    default:
      return Colors.red;
  }
}

Widget chipStatus(String s) {
  final w = warnaStatus(s);
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: w.shade50,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: w.shade300),
    ),
    child: Text(
      s,
      style: TextStyle(
        color: w.shade800,
        fontSize: 11,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

Widget judulBagian(String teks) {
  return Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 8),
    child: Text(teks,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
  );
}

// Foto donat. Kalau link kosong/gagal, tampil ikon donat.
Widget fotoDonat(Donat d,
    {double? lebar, double? tinggi, double radius = 14}) {
  final cadangan = Container(
    width: lebar,
    height: tinggi,
    alignment: Alignment.center,
    color: d.warna.shade100,
    child: Icon(Icons.donut_large, color: d.warna, size: 40),
  );
  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: d.foto.isEmpty
        ? cadangan
        : Image.network(
            d.foto,
            width: lebar,
            height: tinggi,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return Container(
                width: lebar,
                height: tinggi,
                alignment: Alignment.center,
                color: d.warna.shade50,
                child: const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
            errorBuilder: (context, error, stack) => cadangan,
          ),
  );
}

// Kotak statistik yang bisa diklik
Widget kotakStatistik(IconData ikon, String angka, String label,
    MaterialColor warna, VoidCallback aksi) {
  return Material(
    color: warna.shade50,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: aksi,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(ikon, color: warna, size: 28),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(angka,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
            ),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    ),
  );
}

// Kartu pesanan (dipakai Pelanggan dan Admin)
Widget kartuPesanan(Pesanan p,
    {bool tampilAkun = false, List<Widget> aksi = const []}) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('${p.nomor} • ${p.nama}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              chipStatus(p.status),
            ],
          ),
          if (tampilAkun)
            Text('Akun: ${p.akun}', style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          for (final b in p.baris) Text(b),
          const SizedBox(height: 6),
          Text('${formatWaktu(p.waktu)} • ${p.metode}',
              style: const TextStyle(fontSize: 12)),
          const Divider(),
          Row(
            children: [
              const Text('Total'),
              const Spacer(),
              Text(rupiah(p.total),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.pink)),
            ],
          ),
          if (aksi.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, children: aksi),
          ],
        ],
      ),
    ),
  );
}

void tampilStruk(BuildContext context, Pesanan p,
    {String judul = 'Struk Pesanan'}) {
  final batal = p.status == 'Dibatalkan';
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Column(
        children: [
          Icon(batal ? Icons.cancel : Icons.check_circle,
              color: batal ? Colors.red : Colors.green, size: 48),
          const SizedBox(height: 8),
          Text(judul, textAlign: TextAlign.center),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text('DONATOPIA',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const Divider(),
            Text('No. Pesanan : ${p.nomor}'),
            Text('Tanggal     : ${formatWaktu(p.waktu)}'),
            Text('Pemesan     : ${p.nama}'),
            Text('Metode      : ${p.metode}'),
            Text('Status      : ${p.status}'),
            const Divider(),
            for (final b in p.baris)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(b),
              ),
            const Divider(),
            Text('TOTAL: ${rupiah(p.total)}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              batal ? 'Pembayaran: DIBATALKAN' : 'Pembayaran: LUNAS (simulasi)',
              style: TextStyle(
                color: batal ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Terima kasih sudah memesan 🍩',
                style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );
}

Future<void> konfirmBatal(BuildContext context, Pesanan p) async {
  final ya = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Batalkan pesanan?'),
      content: Text(
          'Pesanan ${p.nomor} akan dibatalkan dan stok donat dikembalikan.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Tidak'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Ya, batalkan'),
        ),
      ],
    ),
  );
  if (ya == true) toko.ubahStatus(p, 'Dibatalkan');
}

// =====================================================
// APLIKASI & ALUR MASUK
// =====================================================
class TokoDonatApp extends StatelessWidget {
  const TokoDonatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Donatopia',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.pink,
        scaffoldBackgroundColor: const Color(0xFFFFF5F8),
      ),
      home: const RootPage(),
    );
  }
}

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  String? _peran;
  String _nama = '';

  void _keluar() => setState(() {
        _peran = null;
        _nama = '';
      });

  @override
  Widget build(BuildContext context) {
    if (_peran == 'admin') {
      return AdminPage(onKeluar: _keluar);
    }
    if (_peran == 'pelanggan') {
      return PelangganPage(nama: _nama, onKeluar: _keluar);
    }
    return LoginPage(
      onMasuk: (peran, nama) => setState(() {
        _peran = peran;
        _nama = nama;
      }),
    );
  }
}

// =====================================================
// HALAMAN LOGIN
// =====================================================
class LoginPage extends StatefulWidget {
  final void Function(String peran, String nama) onMasuk;
  const LoginPage({super.key, required this.onMasuk});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _admin = false;
  bool _lihat = false;
  String? _error;
  final TextEditingController _nama = TextEditingController();
  final TextEditingController _user = TextEditingController();
  final TextEditingController _pass = TextEditingController();

  @override
  void dispose() {
    _nama.dispose();
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _masuk() {
    if (_admin) {
      if (_user.text.trim() == 'admin' && _pass.text == 'admin123') {
        widget.onMasuk('admin', 'Admin');
      } else {
        setState(() => _error = 'Username atau kata sandi salah');
      }
    } else {
      final n = _nama.text.trim();
      if (n.isEmpty) {
        setState(() => _error = 'Isi nama Anda dulu');
        return;
      }
      widget.onMasuk('pelanggan', n);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.pink, Colors.orange],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.donut_large, color: Colors.white, size: 72),
                  const SizedBox(height: 8),
                  const Text('Donatopia',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold)),
                  const Text('Masuk untuk melanjutkan',
                      style: TextStyle(color: Colors.white)),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(
                                value: false,
                                label: Text('Pelanggan'),
                                icon: Icon(Icons.person),
                              ),
                              ButtonSegment(
                                value: true,
                                label: Text('Admin'),
                                icon: Icon(Icons.admin_panel_settings),
                              ),
                            ],
                            selected: {_admin},
                            onSelectionChanged: (s) => setState(() {
                              _admin = s.first;
                              _error = null;
                            }),
                          ),
                          const SizedBox(height: 20),
                          if (!_admin)
                            TextField(
                              controller: _nama,
                              onSubmitted: (_) => _masuk(),
                              decoration: const InputDecoration(
                                labelText: 'Nama Anda',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(),
                              ),
                            )
                          else ...[
                            TextField(
                              controller: _user,
                              decoration: const InputDecoration(
                                labelText: 'Username',
                                prefixIcon: Icon(Icons.badge),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _pass,
                              obscureText: !_lihat,
                              onSubmitted: (_) => _masuk(),
                              decoration: InputDecoration(
                                labelText: 'Kata sandi',
                                prefixIcon: const Icon(Icons.lock),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: () =>
                                      setState(() => _lihat = !_lihat),
                                  icon: Icon(_lihat
                                      ? Icons.visibility_off
                                      : Icons.visibility),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Akun demo: admin / admin123',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: 10),
                            Text(_error!,
                                style: const TextStyle(color: Colors.red)),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton(
                              onPressed: _masuk,
                              child: Text(_admin
                                  ? 'Masuk sebagai Admin'
                                  : 'Masuk sebagai Pelanggan'),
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
        ),
      ),
    );
  }
}

// =====================================================
// LEMBAR PILIH VARIAN (adonan + topping) saat tombol + ditekan
// =====================================================
class VarianSheet extends StatefulWidget {
  final Donat donat;
  final int sisa;

  const VarianSheet({super.key, required this.donat, required this.sisa});

  @override
  State<VarianSheet> createState() => _VarianSheetState();
}

class _VarianSheetState extends State<VarianSheet> {
  Adonan _adonan = toko.adonan.first;
  String? _topping;
  int _jumlah = 1;

  bool get _perluTopping => widget.donat.pilihan.isNotEmpty;
  bool get _siap => !_perluTopping || _topping != null;
  int get _hargaSatuan => widget.donat.harga + _adonan.tambahan;

  @override
  Widget build(BuildContext context) {
    final d = widget.donat;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                fotoDonat(d, lebar: 64, tinggi: 64),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.nama,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('${rupiah(d.harga)} / paket (${d.isi} pcs)'),
                      Text('Sisa stok: ${widget.sisa} paket',
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            if (d.keterangan.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Topping: ${d.keterangan}',
                  style: const TextStyle(fontSize: 12)),
            ],
            const SizedBox(height: 16),
            const Text('Pilih Adonan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final a in toko.adonan)
                  ChoiceChip(
                    label: Text(a.tambahan > 0
                        ? '${a.nama} +${rupiah(a.tambahan)}'
                        : a.nama),
                    selected: _adonan == a,
                    onSelected: (_) => setState(() => _adonan = a),
                  ),
              ],
            ),
            if (_perluTopping) ...[
              const SizedBox(height: 16),
              const Text('Pilih Topping / Rasa',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final t in d.pilihan)
                    ChoiceChip(
                      label: Text(t),
                      selected: _topping == t,
                      onSelected: (_) => setState(() => _topping = t),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Jumlah (paket)',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  onPressed:
                      _jumlah > 1 ? () => setState(() => _jumlah--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_jumlah',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  onPressed: _jumlah < widget.sisa
                      ? () => setState(() => _jumlah++)
                      : null,
                  icon: const Icon(Icons.add_circle),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: _siap
                    ? () => Navigator.pop(
                        context, HasilVarian(_adonan, _topping, _jumlah))
                    : null,
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(_siap
                    ? 'Tambah ke Keranjang - ${rupiah(_hargaSatuan * _jumlah)}'
                    : 'Pilih topping dulu'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// HALAMAN PEMBAYARAN (SIMULASI)
// =====================================================
class PembayaranPage extends StatefulWidget {
  final List<ItemKeranjang> item;
  final int total;
  final String namaAwal;

  const PembayaranPage({
    super.key,
    required this.item,
    required this.total,
    required this.namaAwal,
  });

  @override
  State<PembayaranPage> createState() => _PembayaranPageState();
}

class _PembayaranPageState extends State<PembayaranPage> {
  late final TextEditingController _nama =
      TextEditingController(text: widget.namaAwal);
  int _pilih = 0;
  bool _loading = false;

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _bayar() async {
    if (_nama.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi nama pemesan dulu')),
      );
      return;
    }
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 2)); // simulasi memproses
    if (!mounted) return;
    Navigator.pop(
      context,
      HasilBayar(_nama.text.trim(), daftarMetode[_pilih].nama),
    );
  }

  Widget _infoMetode() {
    switch (_pilih) {
      case 1:
        return Column(
          children: [
            const Icon(Icons.qr_code_2, size: 160),
            Text('Scan untuk membayar ${rupiah(widget.total)}'),
            const Text('(Simulasi, bukan QR sungguhan)',
                style: TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        );
      case 2:
        return const Column(
          children: [
            Text('Nomor Virtual Account'),
            SizedBox(height: 4),
            Text('8808 1234 5678 9012',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text('(Simulasi, bukan rekening sungguhan)',
                style: TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        );
      case 3:
        return const Column(
          children: [
            Text('Pembayaran akan dikirim ke aplikasi e-wallet Anda'),
            Text('(Simulasi)',
                style: TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        );
      default:
        return const Column(
          children: [
            Text('Siapkan uang pas dan bayar saat mengambil pesanan'),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran'),
        centerTitle: true,
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Ringkasan Pesanan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  for (final i in widget.item)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                              child:
                                  Text('${i.label} x${i.jumlah} paket')),
                          const SizedBox(width: 8),
                          Text(rupiah(i.subtotal)),
                        ],
                      ),
                    ),
                  const Divider(),
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Total',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Text(rupiah(widget.total),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.pink,
                              fontSize: 16)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nama,
            decoration: const InputDecoration(
              labelText: 'Nama pemesan',
              prefixIcon: Icon(Icons.person),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Metode Pembayaran',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          for (var i = 0; i < daftarMetode.length; i++)
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: _pilih == i ? Colors.pink : Colors.transparent,
                  width: 2,
                ),
              ),
              child: ListTile(
                leading: Icon(daftarMetode[i].ikon, color: Colors.pink),
                title: Text(daftarMetode[i].nama),
                subtitle: Text(daftarMetode[i].keterangan),
                trailing: Icon(
                  _pilih == i
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: Colors.pink,
                ),
                onTap: () => setState(() => _pilih = i),
              ),
            ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(child: _infoMetode()),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: _loading ? null : _bayar,
              child: _loading
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        ),
                        SizedBox(width: 12),
                        Text('Memproses pembayaran...'),
                      ],
                    )
                  : Text('Bayar ${rupiah(widget.total)}'),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// HALAMAN PELANGGAN
// =====================================================
class PelangganPage extends StatefulWidget {
  final String nama;
  final VoidCallback onKeluar;

  const PelangganPage({super.key, required this.nama, required this.onKeluar});

  @override
  State<PelangganPage> createState() => _PelangganPageState();
}

class _PelangganPageState extends State<PelangganPage> {
  final List<ItemKeranjang> _keranjang = [];

  // 0 Beranda, 1 Keranjang, 2 Riwayat, 3 Profil
  int _halaman = 0;
  bool _modeMenu = false; // true = daftar semua donat
  String _cari = '';

  final List<String> _judul = [
    'Donatopia',
    'Keranjang',
    'Riwayat Pesanan',
    'Profil',
  ];

  List<Donat> get _donat => toko.donat;

  List<Pesanan> get _pesananSaya =>
      toko.pesanan.where((p) => p.akun == widget.nama).toList();

  int get _jumlahKeranjang =>
      _keranjang.fold<int>(0, (a, i) => a + i.jumlah);
  int get _totalStok => _donat.fold<int>(0, (a, d) => a + d.stok);
  int get _total => _keranjang.fold<int>(0, (t, i) => t + i.subtotal);

  int _terpakai(Donat d) => _keranjang
      .where((i) => i.donat == d)
      .fold<int>(0, (a, i) => a + i.jumlah);

  void _pesanSnack(String teks) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  void _keHalaman(int index) {
    setState(() {
      _modeMenu = false;
      _halaman = index;
    });
  }

  void _bukaMenu() {
    setState(() {
      _cari = '';
      _modeMenu = true;
      _halaman = 0;
    });
  }

  Future<void> _pilihVarian(Donat d) async {
    final sisa = d.stok - _terpakai(d);
    if (sisa <= 0) {
      _pesanSnack('Stok ${d.nama} tidak cukup');
      return;
    }
    final hasil = await showModalBottomSheet<HasilVarian>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => VarianSheet(donat: d, sisa: sisa),
    );
    if (hasil == null || !mounted) return;

    setState(() {
      final index = _keranjang.indexWhere((i) =>
          i.donat == d &&
          i.adonan == hasil.adonan &&
          i.topping == hasil.topping);
      if (index >= 0) {
        _keranjang[index].jumlah += hasil.jumlah;
      } else {
        _keranjang
            .add(ItemKeranjang(d, hasil.adonan, hasil.topping, hasil.jumlah));
      }
    });
    _pesanSnack('${d.nama} ditambahkan ke keranjang');
  }

  void _tambahItem(ItemKeranjang i) {
    if (_terpakai(i.donat) >= i.donat.stok) {
      _pesanSnack('Stok tidak cukup');
      return;
    }
    setState(() => i.jumlah++);
  }

  void _kurangItem(ItemKeranjang i) {
    setState(() {
      i.jumlah--;
      if (i.jumlah <= 0) _keranjang.remove(i);
    });
  }

  Future<void> _bukaPembayaran() async {
    final hilang =
        _keranjang.where((i) => !toko.donat.contains(i.donat)).toList();
    if (hilang.isNotEmpty) {
      setState(() => _keranjang.removeWhere((i) => hilang.contains(i)));
      _pesanSnack('Ada donat yang sudah tidak tersedia, dihapus dari keranjang');
      return;
    }
    for (final i in _keranjang) {
      if (_terpakai(i.donat) > i.donat.stok) {
        _pesanSnack('Stok ${i.donat.nama} tidak cukup, kurangi jumlahnya');
        return;
      }
    }

    final hasil = await Navigator.push<HasilBayar>(
      context,
      MaterialPageRoute(
        builder: (_) => PembayaranPage(
          item: List<ItemKeranjang>.from(_keranjang),
          total: _total,
          namaAwal: widget.nama,
        ),
      ),
    );
    if (hasil == null || !mounted) return;

    final rincian = _keranjang
        .map((i) => ItemKeranjang(i.donat, i.adonan, i.topping, i.jumlah))
        .toList();

    final p = toko.buatPesanan(
      akun: widget.nama,
      nama: hasil.nama,
      rincian: rincian,
      total: _total,
      metode: hasil.metode,
    );

    setState(() {
      _keranjang.clear();
      _modeMenu = false;
      _halaman = 2;
    });
    tampilStruk(context, p, judul: 'Pembayaran Berhasil');
  }

  // ---------- Komponen kecil ----------

  Widget _tombolFavorit(Donat d) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => toko.toggleFavorit(d),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            d.favorit ? Icons.favorite : Icons.favorite_border,
            color: Colors.pink,
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _kartuFoto(Donat d) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: fotoDonat(d,
                      lebar: double.infinity,
                      tinggi: double.infinity,
                      radius: 0),
                ),
                Positioned(top: 8, right: 8, child: _tombolFavorit(d)),
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(d.kategori,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 11)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 4, 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(rupiah(d.harga),
                          style: const TextStyle(
                              color: Colors.pink,
                              fontWeight: FontWeight.w600)),
                      Text(
                          '${d.isi} pcs • ${d.stok == 0 ? 'Habis' : 'Stok ${d.stok}'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 11,
                              color: d.stok == 0 ? Colors.red : null)),
                    ],
                  ),
                ),
                IconButton.filled(
                  onPressed: d.stok == 0 ? null : () => _pilihVarian(d),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Halaman ----------

  Widget _beranda() {
    final infoAdonan = toko.adonan
        .where((a) => a.tambahan > 0)
        .map((a) => 'Adonan ${a.nama} +${rupiah(a.tambahan)}')
        .join('  •  ');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Halo, ${widget.nama}! 👋',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const Text('Selamat datang, Sahabat Donat!',
            style: TextStyle(fontSize: 12)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Colors.pink, Colors.orange],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.donut_large, color: Colors.white, size: 40),
              SizedBox(height: 8),
              Text('Donatopia',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              Text('Pilih donat favoritmu, tambah topping sesukamu!',
                  style: TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
        ),
        if (infoAdonan.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.shade200),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(infoAdonan,
                      style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: [
            kotakStatistik(Icons.donut_large, '${_donat.length}',
                'Jenis Donat', Colors.blue, _bukaMenu),
            kotakStatistik(Icons.inventory_2, '$_totalStok', 'Stok (paket)',
                Colors.green, _bukaMenu),
            kotakStatistik(Icons.shopping_cart, '$_jumlahKeranjang',
                'Di Keranjang', Colors.orange, () => _keHalaman(1)),
            kotakStatistik(Icons.receipt_long, '${_pesananSaya.length}',
                'Pesanan Saya', Colors.teal, () => _keHalaman(2)),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton.icon(
            onPressed: _bukaMenu,
            icon: const Icon(Icons.donut_large),
            label: const Text('Lihat Menu Donat'),
          ),
        ),
      ],
    );
  }

  Widget _menu() {
    final hasil = _donat
        .where((d) => d.nama.toLowerCase().contains(_cari.toLowerCase()))
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: (teks) => setState(() => _cari = teks),
            decoration: InputDecoration(
              hintText: 'Cari donat...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
        ),
        Expanded(
          child: hasil.isEmpty
              ? const Center(child: Text('Donat tidak ditemukan'))
              : GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisExtent: 260,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: hasil.length,
                  itemBuilder: (context, i) => _kartuFoto(hasil[i]),
                ),
        ),
      ],
    );
  }

  Widget _halamanKeranjang() {
    if (_keranjang.isEmpty) {
      return const Center(child: Text('Keranjang masih kosong'));
    }
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final i in _keranjang)
                Card(
                  child: ListTile(
                    leading: fotoDonat(i.donat, lebar: 56, tinggi: 56),
                    title: Text(i.donat.nama,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      '${i.detail.isEmpty ? 'Tanpa varian' : i.detail}\n'
                      '${i.donat.isi} pcs/paket • ${rupiah(i.subtotal)}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _kurangItem(i),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('${i.jumlah}'),
                        IconButton(
                          onPressed: () => _tambahItem(i),
                          icon: const Icon(Icons.add_circle),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _bukaPembayaran,
              icon: const Icon(Icons.payment),
              label: Text('Lanjut ke Pembayaran - ${rupiah(_total)}'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _halamanRiwayat() {
    final daftar = _pesananSaya;
    if (daftar.isEmpty) {
      return const Center(child: Text('Belum ada pesanan'));
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final p in daftar)
          kartuPesanan(
            p,
            aksi: [
              OutlinedButton.icon(
                onPressed: () => tampilStruk(context, p),
                icon: const Icon(Icons.receipt),
                label: const Text('Struk'),
              ),
              if (p.status == 'Diproses')
                OutlinedButton(
                  onPressed: () => konfirmBatal(context, p),
                  child: const Text('Batalkan'),
                ),
            ],
          ),
      ],
    );
  }

  Widget _halamanProfil() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 16),
        const Center(
          child: CircleAvatar(radius: 45, child: Icon(Icons.person, size: 50)),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(widget.nama,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        const Center(child: Text('Pelanggan')),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Total pesanan'),
            trailing: Text('${_pesananSaya.length}'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('Donat favorit'),
            trailing: Text('${_donat.where((d) => d.favorit).length}'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.location_on),
            title: Text('Makassar, Sulawesi Selatan'),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: widget.onKeluar,
          icon: const Icon(Icons.logout),
          label: const Text('Keluar'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: toko,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_modeMenu ? 'Menu Donat' : _judul[_halaman]),
            centerTitle: true,
            backgroundColor: Colors.pink,
            foregroundColor: Colors.white,
            leading: _modeMenu
                ? IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => setState(() => _modeMenu = false),
                  )
                : null,
            actions: _modeMenu
                ? [
                    IconButton(
                      onPressed: () => _keHalaman(1),
                      icon: Badge(
                        isLabelVisible: _jumlahKeranjang > 0,
                        label: Text('$_jumlahKeranjang'),
                        child: const Icon(Icons.shopping_cart),
                      ),
                    ),
                  ]
                : null,
          ),
          body: _modeMenu
              ? _menu()
              : IndexedStack(
                  index: _halaman,
                  children: [
                    _beranda(),
                    _halamanKeranjang(),
                    _halamanRiwayat(),
                    _halamanProfil(),
                  ],
                ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _halaman,
            onDestinationSelected: _keHalaman,
            destinations: [
              const NavigationDestination(
                  icon: Icon(Icons.home), label: 'Beranda'),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: _jumlahKeranjang > 0,
                  label: Text('$_jumlahKeranjang'),
                  child: const Icon(Icons.shopping_cart),
                ),
                label: 'Keranjang',
              ),
              const NavigationDestination(
                  icon: Icon(Icons.history), label: 'Riwayat'),
              const NavigationDestination(
                  icon: Icon(Icons.person), label: 'Profil'),
            ],
          ),
        );
      },
    );
  }
}

// =====================================================
// FORM TAMBAH / UBAH DONAT (untuk Admin)
// =====================================================
class FormDonatSheet extends StatefulWidget {
  final Donat? donat;
  const FormDonatSheet({super.key, this.donat});

  @override
  State<FormDonatSheet> createState() => _FormDonatSheetState();
}

class _FormDonatSheetState extends State<FormDonatSheet> {
  late final TextEditingController _nama =
      TextEditingController(text: widget.donat?.nama ?? '');
  late final TextEditingController _kategori =
      TextEditingController(text: widget.donat?.kategori ?? '');
  late final TextEditingController _harga = TextEditingController(
      text: widget.donat == null ? '' : '${widget.donat!.harga}');
  late final TextEditingController _isi = TextEditingController(
      text: widget.donat == null ? '3' : '${widget.donat!.isi}');
  late final TextEditingController _stok = TextEditingController(
      text: widget.donat == null ? '' : '${widget.donat!.stok}');
  late final TextEditingController _pilihan =
      TextEditingController(text: widget.donat?.pilihan.join(', ') ?? '');
  late final TextEditingController _keterangan =
      TextEditingController(text: widget.donat?.keterangan ?? '');
  late final TextEditingController _foto =
      TextEditingController(text: widget.donat?.foto ?? '');
  String? _error;

  @override
  void dispose() {
    _nama.dispose();
    _kategori.dispose();
    _harga.dispose();
    _isi.dispose();
    _stok.dispose();
    _pilihan.dispose();
    _keterangan.dispose();
    _foto.dispose();
    super.dispose();
  }

  void _simpan() {
    final nama = _nama.text.trim();
    final kategori = _kategori.text.trim();
    final harga = int.tryParse(_harga.text.trim().replaceAll('.', ''));
    final isi = int.tryParse(_isi.text.trim());
    final stok = int.tryParse(_stok.text.trim().replaceAll('.', ''));

    if (nama.isEmpty) {
      setState(() => _error = 'Nama donat wajib diisi');
      return;
    }
    if (harga == null || harga <= 0) {
      setState(() => _error = 'Harga paket harus berupa angka lebih dari 0');
      return;
    }
    if (isi == null || isi <= 0) {
      setState(() => _error = 'Isi per paket harus berupa angka lebih dari 0');
      return;
    }
    if (stok == null || stok < 0) {
      setState(() => _error = 'Stok harus berupa angka (0 atau lebih)');
      return;
    }

    final pilihan = _pilihan.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    Navigator.pop(
      context,
      Donat(
        nama,
        kategori.isEmpty ? 'Umum' : kategori,
        harga,
        isi,
        stok,
        widget.donat?.warna ??
            Colors.primaries[toko.donat.length % Colors.primaries.length],
        _foto.text.trim(),
        pilihan: pilihan,
        keterangan: _keterangan.text.trim(),
        favorit: widget.donat?.favorit ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.donat != null;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(edit ? 'Ubah Donat' : 'Tambah Donat Baru',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _nama,
              decoration: const InputDecoration(
                labelText: 'Nama donat',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _kategori,
              decoration: const InputDecoration(
                labelText: 'Kategori (contoh: Glaze, Dusting)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _harga,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga paket (Rp)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _isi,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Isi (pcs)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _stok,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Stok (paket)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _pilihan,
              decoration: const InputDecoration(
                labelText: 'Pilihan topping/rasa (pisahkan koma)',
                helperText: 'Contoh: Kacang, Almond, Meises. Kosongkan jika tetap.',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _keterangan,
              decoration: const InputDecoration(
                labelText: 'Keterangan topping tetap (boleh kosong)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _foto,
              decoration: const InputDecoration(
                labelText: 'Link foto (boleh kosong)',
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _simpan,
                child: Text(edit ? 'Simpan Perubahan' : 'Tambahkan Donat'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// FORM TAMBAH / UBAH ADONAN (untuk Admin)
// =====================================================
class FormAdonanDialog extends StatefulWidget {
  final Adonan? adonan;
  const FormAdonanDialog({super.key, this.adonan});

  @override
  State<FormAdonanDialog> createState() => _FormAdonanDialogState();
}

class _FormAdonanDialogState extends State<FormAdonanDialog> {
  late final TextEditingController _nama =
      TextEditingController(text: widget.adonan?.nama ?? '');
  late final TextEditingController _harga = TextEditingController(
      text: widget.adonan == null ? '' : '${widget.adonan!.tambahan}');
  String? _error;

  @override
  void dispose() {
    _nama.dispose();
    _harga.dispose();
    super.dispose();
  }

  void _simpan() {
    final nama = _nama.text.trim();
    final teksHarga = _harga.text.trim().replaceAll('.', '');
    final harga = teksHarga.isEmpty ? 0 : int.tryParse(teksHarga);
    if (nama.isEmpty) {
      setState(() => _error = 'Nama adonan wajib diisi');
      return;
    }
    if (harga == null || harga < 0) {
      setState(() => _error = 'Harga harus berupa angka');
      return;
    }
    Navigator.pop(context, Adonan(nama, harga));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.adonan == null ? 'Tambah Adonan' : 'Ubah Adonan'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nama,
            decoration: const InputDecoration(
              labelText: 'Nama adonan (contoh: Labu)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _harga,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Tambahan harga per paket (Rp, 0 = gratis)',
              border: OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}

// =====================================================
// HALAMAN ADMIN
// =====================================================
class AdminPage extends StatefulWidget {
  final VoidCallback onKeluar;
  const AdminPage({super.key, required this.onKeluar});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  // 0 Dashboard, 1 Pesanan, 2 Menu, 3 Adonan
  int _tab = 0;
  String _filter = 'Semua';

  final List<String> _judul = [
    'Dashboard',
    'Kelola Pesanan',
    'Kelola Menu',
    'Kelola Adonan',
  ];

  // ---------- Aksi ----------

  Future<void> _formDonat([Donat? d]) async {
    final hasil = await showModalBottomSheet<Donat>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FormDonatSheet(donat: d),
    );
    if (hasil == null) return;
    if (d == null) {
      toko.tambahDonat(hasil);
    } else {
      d.nama = hasil.nama;
      d.kategori = hasil.kategori;
      d.harga = hasil.harga;
      d.isi = hasil.isi;
      d.stok = hasil.stok;
      d.foto = hasil.foto;
      d.pilihan = hasil.pilihan;
      d.keterangan = hasil.keterangan;
      toko.refresh();
    }
  }

  Future<void> _hapusDonat(Donat d) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus donat?'),
        content: Text('${d.nama} akan dihapus dari menu.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya == true) toko.hapusDonat(d);
  }

  Future<void> _formAdonan([Adonan? a]) async {
    final hasil = await showDialog<Adonan>(
      context: context,
      builder: (_) => FormAdonanDialog(adonan: a),
    );
    if (hasil == null) return;
    if (a == null) {
      toko.tambahAdonan(hasil);
    } else {
      a.nama = hasil.nama;
      a.tambahan = hasil.tambahan;
      toko.refresh();
    }
  }

  void _hapusAdonan(Adonan a) {
    if (toko.adonan.length <= 1) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
            content: Text('Minimal harus ada satu jenis adonan')));
      return;
    }
    toko.hapusAdonan(a);
  }

  List<Widget> _aksiAdmin(Pesanan p) {
    if (p.status == 'Diproses') {
      return [
        FilledButton(
          onPressed: () => toko.ubahStatus(p, 'Siap Diambil'),
          child: const Text('Siap Diambil'),
        ),
        OutlinedButton(
          onPressed: () => konfirmBatal(context, p),
          child: const Text('Batalkan'),
        ),
      ];
    }
    if (p.status == 'Siap Diambil') {
      return [
        FilledButton(
          onPressed: () => toko.ubahStatus(p, 'Selesai'),
          child: const Text('Tandai Selesai'),
        ),
        OutlinedButton(
          onPressed: () => konfirmBatal(context, p),
          child: const Text('Batalkan'),
        ),
      ];
    }
    return [];
  }

  // ---------- Halaman ----------

  Widget _dashboard() {
    final aktif = toko.pesanan.where((p) => p.status != 'Dibatalkan').toList();
    final pendapatan = aktif.fold<int>(0, (a, p) => a + p.total);
    final diproses = toko.pesanan.where((p) => p.status == 'Diproses').length;
    final menipis = toko.donat.where((d) => d.stok <= 3).toList();

    final Map<String, int> terjual = {};
    for (final p in aktif) {
      for (final i in p.rincian) {
        terjual[i.donat.nama] = (terjual[i.donat.nama] ?? 0) + i.jumlah;
      }
    }
    final urut = terjual.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Halo, Admin! 👋',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const Text('Ringkasan toko Donatopia',
            style: TextStyle(fontSize: 12)),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: [
            kotakStatistik(Icons.payments, rupiah(pendapatan), 'Pendapatan',
                Colors.green, () => setState(() {
                      _filter = 'Semua';
                      _tab = 1;
                    })),
            kotakStatistik(Icons.receipt_long, '${toko.pesanan.length}',
                'Total Pesanan', Colors.blue, () => setState(() {
                      _filter = 'Semua';
                      _tab = 1;
                    })),
            kotakStatistik(Icons.pending_actions, '$diproses',
                'Perlu Diproses', Colors.orange, () => setState(() {
                      _filter = 'Diproses';
                      _tab = 1;
                    })),
            kotakStatistik(Icons.warning_amber, '${menipis.length}',
                'Stok Menipis', Colors.red, () => setState(() => _tab = 2)),
          ],
        ),
        const SizedBox(height: 8),
        judulBagian('Donat Terlaris 🔥'),
        Card(
          child: urut.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Belum ada penjualan'),
                )
              : Column(
                  children: [
                    for (var n = 0; n < urut.length && n < 3; n++)
                      ListTile(
                        leading: CircleAvatar(child: Text('${n + 1}')),
                        title: Text(urut[n].key),
                        trailing: Text('${urut[n].value} paket',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
        ),
        judulBagian('Stok Menipis ⚠️'),
        Card(
          child: menipis.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Semua stok aman ✅'),
                )
              : Column(
                  children: [
                    for (final d in menipis)
                      ListTile(
                        leading: fotoDonat(d, lebar: 40, tinggi: 40),
                        title: Text(d.nama),
                        subtitle: const Text('Ketuk untuk tambah stok'),
                        trailing: Text('Sisa ${d.stok} paket',
                            style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold)),
                        onTap: () => _formDonat(d),
                      ),
                  ],
                ),
        ),
        judulBagian('Pesanan Terbaru'),
        if (toko.pesanan.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Belum ada pesanan masuk'),
            ),
          )
        else ...[
          for (final p in toko.pesanan.take(3))
            kartuPesanan(p, tampilAkun: true, aksi: _aksiAdmin(p)),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() {
                _filter = 'Semua';
                _tab = 1;
              }),
              child: const Text('Lihat semua pesanan'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _halamanPesanan() {
    final daftar = _filter == 'Semua'
        ? toko.pesanan
        : toko.pesanan.where((p) => p.status == _filter).toList();
    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            children: [
              for (final f in ['Semua', ...statusList])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: daftar.isEmpty
              ? const Center(child: Text('Tidak ada pesanan'))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  children: [
                    for (final p in daftar)
                      kartuPesanan(p, tampilAkun: true, aksi: _aksiAdmin(p)),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _halamanMenu() {
    if (toko.donat.isEmpty) {
      return const Center(
          child: Text('Belum ada donat. Tekan "Tambah Donat".'));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
      children: [
        for (final d in toko.donat)
          Card(
            child: ListTile(
              leading: fotoDonat(d, lebar: 56, tinggi: 56),
              title: Text(d.nama,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                '${d.kategori} • ${rupiah(d.harga)} / ${d.isi} pcs\n'
                'Stok: ${d.stok} paket${d.stok <= 3 ? '  ⚠ menipis' : ''}',
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Ubah',
                    onPressed: () => _formDonat(d),
                    icon: const Icon(Icons.edit),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    onPressed: () => _hapusDonat(d),
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _halamanAdonan() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
      children: [
        for (final a in toko.adonan)
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.bakery_dining)),
              title: Text(a.nama,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  a.tambahan > 0 ? '+ ${rupiah(a.tambahan)} / paket' : 'Gratis'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Ubah',
                    onPressed: () => _formAdonan(a),
                    icon: const Icon(Icons.edit),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    onPressed: () => _hapusAdonan(a),
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: toko,
      builder: (context, _) {
        final diproses =
            toko.pesanan.where((p) => p.status == 'Diproses').length;
        return Scaffold(
          appBar: AppBar(
            title: Text('Admin • ${_judul[_tab]}'),
            centerTitle: true,
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: 'Keluar',
                onPressed: widget.onKeluar,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: IndexedStack(
            index: _tab,
            children: [
              _dashboard(),
              _halamanPesanan(),
              _halamanMenu(),
              _halamanAdonan(),
            ],
          ),
          floatingActionButton: _tab == 2
              ? FloatingActionButton.extended(
                  onPressed: () => _formDonat(),
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Donat'),
                )
              : _tab == 3
                  ? FloatingActionButton.extended(
                      onPressed: () => _formAdonan(),
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah Adonan'),
                    )
                  : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              const NavigationDestination(
                  icon: Icon(Icons.dashboard), label: 'Dashboard'),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: diproses > 0,
                  label: Text('$diproses'),
                  child: const Icon(Icons.receipt_long),
                ),
                label: 'Pesanan',
              ),
              const NavigationDestination(
                  icon: Icon(Icons.donut_large), label: 'Menu'),
              const NavigationDestination(
                  icon: Icon(Icons.bakery_dining), label: 'Adonan'),
            ],
          ),
        );
      },
    );
  }
}