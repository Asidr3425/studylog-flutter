import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';

import 'core/tema_siam.dart';
import 'data/report_repository.dart';
import 'screens/laporan/laporan_fasilitas_page.dart';
import 'ui/layar/akademik/krs/entri_krs_page.dart';
import 'ui/layar/akademik/krs/krs_view_model.dart';
import 'ui/layar/beranda/beranda_siam_page.dart';
import 'ui/layar/jadwal/jadwal_kalender_page.dart';
import 'ui/layar/lms/lms_page.dart';
import 'ui/layar/pengaturan/pengaturan_page.dart';
import 'ui/layar/pengaturan/pengaturan_view_model.dart';
import 'viewmodels/laporan_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();
  runApp(
    LiquidGlassWidgets.wrap(
      adaptiveQuality: true,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CatatanStore()),
          ChangeNotifierProvider(
            create: (_) => LaporanViewModel(ReportRepository()),
          ),
          ChangeNotifierProvider(create: (_) => KrsViewModel()),
          ChangeNotifierProvider(create: (_) => PengaturanViewModel()),
        ],
        child: const StudyLogApp(),
      ),
    ),
  );
}

class CatatanMini {
  final String mataKuliah;
  final String judul;
  final String isi;
  const CatatanMini(this.mataKuliah, this.judul, this.isi);
}

class CatatanStore extends ChangeNotifier {
  final List<CatatanMini> _data = [];
  List<CatatanMini> get data => List.unmodifiable(_data);

  void tambah(CatatanMini catatan) {
    _data.add(catatan);
    notifyListeners();
  }
}

class StudyLogApp extends StatelessWidget {
  const StudyLogApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SIAM Mobile | Universitas Mulia',
        theme: TemaSiam.terang(),
        darkTheme: TemaSiam.gelap(),
        themeMode: context.watch<PengaturanViewModel>().modeTema,
        home: const BerandaPage(),
      );
}

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});
  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final halaman = <Widget>[
      BerandaSiamPage(
        onBukaCatatan: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DaftarPage()),
        ),
        onBukaLaporan: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LaporanFasilitasPage()),
        ),
      ),
      const EntriKrsPage(),
      const JadwalKalenderPage(),
      const LmsPage(),
      const PengaturanPage(),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _tab, children: halaman),
      bottomNavigationBar: GlassTabBar.bottom(
        selectedIndex: _tab,
        onTabSelected: (i) => setState(() => _tab = i),
        selectedIconColor: TemaSiam.mariner,
        selectedLabelColor: TemaSiam.mariner,
        tabs: const [
          GlassTab(
            icon: Icon(CupertinoIcons.house),
            activeIcon: Icon(CupertinoIcons.house_fill),
            label: 'Beranda',
          ),
          GlassTab(
            icon: Icon(CupertinoIcons.add_circled),
            activeIcon: Icon(CupertinoIcons.add_circled_solid),
            label: 'KRS',
          ),
          GlassTab(
            icon: Icon(CupertinoIcons.calendar),
            activeIcon: Icon(CupertinoIcons.calendar_today),
            label: 'Jadwal',
          ),
          GlassTab(
            icon: Icon(CupertinoIcons.collections),
            activeIcon: Icon(CupertinoIcons.collections_solid),
            label: 'LMS',
          ),
          GlassTab(
            icon: Icon(CupertinoIcons.settings),
            activeIcon: Icon(CupertinoIcons.settings_solid),
            label: 'Setting',
          ),
        ],
      ),
    );
  }
}

class DaftarPage extends StatelessWidget {
  const DaftarPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Daftar Catatan')),
        body: Consumer<CatatanStore>(builder: (context, store, _) {
          if (store.data.isEmpty) {
            return const Center(child: Text('Belum ada catatan. Tambahkan melalui tombol +.'));
          }
          return ListView.builder(
            itemCount: store.data.length,
            itemBuilder: (context, index) {
              final item = store.data[index];
              return ListTile(
                title: Text(item.judul),
                subtitle: Text(item.mataKuliah),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => DetailPage(catatan: item))),
              );
            },
          );
        }),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const FormPage())),
          child: const Icon(Icons.add),
        ),
      );
}

class DetailPage extends StatelessWidget {
  final CatatanMini catatan;
  const DetailPage({super.key, required this.catatan});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Detail Catatan')),
        body: Padding(padding: const EdgeInsets.all(20), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(catatan.mataKuliah, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 12),
            Text(catatan.judul, style: Theme.of(context).textTheme.headlineMedium),
            const Divider(height: 32),
            Text(catatan.isi),
          ],
        )),
      );
}

class FormPage extends StatefulWidget {
  const FormPage({super.key});
  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _form = GlobalKey<FormState>();
  final _mk = TextEditingController();
  final _judul = TextEditingController();
  final _isi = TextEditingController();

  @override
  void dispose() {
    _mk.dispose(); _judul.dispose(); _isi.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tambah Catatan')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Form(key: _form, child: Column(children: [
            _field(_mk, 'Mata kuliah'),
            const SizedBox(height: 12),
            _field(_judul, 'Judul'),
            const SizedBox(height: 12),
            _field(_isi, 'Isi', baris: 4),
          ])),
          const SizedBox(height: 20),
          FilledButton(onPressed: () {
            if (!_form.currentState!.validate()) return;
            context.read<CatatanStore>().tambah(CatatanMini(
              _mk.text.trim(), _judul.text.trim(), _isi.text.trim()));
            Navigator.pop(context);
          }, child: const Text('Simpan Sementara')),
        ]),
      );

  Widget _field(TextEditingController controller, String label, {int baris = 1}) {
    return TextFormField(
      controller: controller, maxLines: baris,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: (nilai) => (nilai == null || nilai.trim().isEmpty)
          ? '$label wajib diisi' : null,
    );
  }
}
