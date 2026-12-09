// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

const _paper = Color(0xFFF7F1E3);
const _surface = Color(0xFFEFE4CC);
const _ink = Color(0xFF1E4634);
const _leaf = Color(0xFF2E6B4F);
const _gold = Color(0xFFC9A227);
const _night = Color(0xFF10231B);

void main() => runApp(const MuroqibApp());

class MuroqibApp extends StatelessWidget {
  const MuroqibApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Muroqib',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        home: const Shell(),
      );

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: dark ? _night : _paper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _ink,
        brightness: brightness,
        surface: dark ? _night : _paper,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? _night : _paper,
        foregroundColor: dark ? Colors.white : _ink,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? const Color(0xFF183528) : _surface,
        indicatorColor: dark ? _leaf : const Color(0xFFDCE8D5),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(fontWeight: FontWeight.w600, color: dark ? Colors.white : _ink),
        ),
      ),
      cardTheme: CardThemeData(
        color: dark ? const Color(0xFF183528) : _surface,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      useMaterial3: true,
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;
  static const _pages = [BerandaPage(), MushafPage(), SetoranPage(), MurajaahPage()];
  static const _labels = ['Beranda', 'Mushaf', 'Setoran', "Muraja'ah"];
  static const _icons = [Icons.home_outlined, Icons.menu_book_outlined, Icons.mic_none, Icons.refresh];
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(_labels[_index]), actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.settings_outlined), tooltip: 'Pengaturan')]),
        body: IndexedStack(index: _index, children: _pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (value) => setState(() => _index = value),
          destinations: [for (var i = 0; i < _labels.length; i++) NavigationDestination(icon: Icon(_icons[i]), label: _labels[i])],
        ),
      );
}

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
        Text('Assalamu’alaikum', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text('Mari lanjutkan bacaan', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        const _BookmarkCard(),
        const SizedBox(height: 16),
        Row(children: [Expanded(child: _ActionCard(icon: Icons.mic_none, title: 'Setoran', subtitle: 'Semak hafalan')), const SizedBox(width: 12), Expanded(child: _ActionCard(icon: Icons.refresh, title: "Muraja'ah", subtitle: 'Jadwal hari ini'))]),
        const SizedBox(height: 24),
        Text('Catatan semakan', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Card(child: ListTile(leading: Icon(Icons.notes_outlined, color: _gold), title: Text('Belum ada catatan'), subtitle: Text('Catatan dari sesi setoran akan muncul di sini.'))),
      ]);
}

class _BookmarkCard extends StatelessWidget {
  const _BookmarkCard();
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Icon(Icons.bookmark_border, color: _gold), const SizedBox(width: 8), Text('Pembatas terakhir', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))]),
        const SizedBox(height: 14),
        Text('Al-Fatihah', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: _ink)),
        const Text('Ayat 1  •  Halaman 1'),
        const SizedBox(height: 14),
        FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.arrow_forward), label: const Text('Lanjut baca')),
      ])));
}

class _ActionCard extends StatelessWidget {
  final IconData icon; final String title; final String subtitle;
  const _ActionCard({required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: _leaf, size: 30),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      );
}

class MushafPage extends StatelessWidget {
  const MushafPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Halaman 1 dari 604', style: Theme.of(context).textTheme.titleMedium), IconButton(onPressed: () {}, icon: const Icon(Icons.search), tooltip: 'Cari')]),
        const Divider(color: _gold),
        Text('سُورَةُ الْفَاتِحَةِ', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: _ink, fontWeight: FontWeight.bold)),
        const SizedBox(height: 18),
        for (final ayah in const ['بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ', 'الرَّحْمَٰنِ الرَّحِيمِ']) Card(margin: const EdgeInsets.only(bottom: 10), child: Padding(padding: const EdgeInsets.all(16), child: Text(ayah, textAlign: TextAlign.right, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 25, height: 1.8, fontFamily: 'serif')))),
        const SizedBox(height: 12),
        const Text('Data Quran akan diisi melalui pipeline Tanzil + QUL pada fase data.', textAlign: TextAlign.center),
      ]);
}

class SetoranPage extends StatelessWidget {
  const SetoranPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [Text('Sesi majelis', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 8), const Text('Semak hafalan secara lokal. Model AI akan disiapkan saat pertama kali memulai setoran.'), const SizedBox(height: 20), Card(child: ListTile(leading: const Icon(Icons.download_outlined, color: _gold), title: const Text('Model semakan belum disiapkan'), subtitle: const Text('Unduh 18,9 MB saat fitur ini diaktifkan.'), trailing: OutlinedButton(onPressed: () {}, child: const Text('Siapkan')))), const SizedBox(height: 16), FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.mic), label: const Text('Mulai setoran'))]);
}

class MurajaahPage extends StatelessWidget {
  const MurajaahPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [Text("Muraja'ah hari ini", style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 8), const Text('Jadwal dibangun dari riwayat setoran, bukan hitungan streak.'), const SizedBox(height: 20), const Card(child: ListTile(leading: Icon(Icons.check_circle_outline, color: _leaf), title: Text('Belum ada yang jatuh tempo'), subtitle: Text('Selesaikan sesi setoran untuk membangun jadwal muraja’ah.')))]);
}
