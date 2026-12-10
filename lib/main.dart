// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:permission_handler/permission_handler.dart';

import 'app/app_services.dart';
import 'app/audio_controller.dart';
import 'data/repositories/audio_repository.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'data/database/muroqib_database.dart';
import 'data/database/quran_database.dart';
import 'data/repositories/mushaf_repository.dart';
import 'data/repositories/model_download_repository.dart';
import 'data/repositories/muroqib_repository.dart';
import 'data/repositories/tasmi_recognizer.dart';
import 'data/repositories/tasmi_session_controller.dart';
import 'domain/models/tasmi.dart';
import 'domain/models/ayat.dart';
import 'domain/models/halaman_mushaf.dart';
import 'domain/models/surah.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.muroqib.ai.audio',
    androidNotificationChannelName: 'Murottal',
    androidNotificationOngoing: false,
  );
  final models = ModelDownloadRepository();
  final services = AppServices(
    mushaf: MushafRepository(QuranDatabase()),
    user: MuroqibRepository(MuroqibDatabase()),
    models: models,
    recognizer: TasmiRecognizer(models),
    audio: AudioController(),
    audioRepository: AudioRepository(),
  );
  runApp(MuroqibApp(services: services));
}

class MuroqibApp extends StatelessWidget {
  const MuroqibApp({this.services, super.key});

  final AppServices? services;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Muroqib',
    debugShowCheckedModeBanner: false,
    themeMode: ThemeMode.system,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    home: Shell(services: services ?? _fallbackServices()),
  );
}

AppServices _fallbackServices() {
  final models = ModelDownloadRepository();
  return AppServices(
    mushaf: MushafRepository(QuranDatabase()),
    user: MuroqibRepository(MuroqibDatabase()),
    models: models,
    recognizer: TasmiRecognizer(models),
    audio: AudioController(),
    audioRepository: AudioRepository(),
  );
}

class Shell extends StatefulWidget {
  const Shell({required this.services, super.key});

  final AppServices services;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;
  int? _requestedPage;
  int _positionRevision = 0;
  int _sessionRevision = 0;

  static const _labels = ['Beranda', 'Mushaf', 'Setoran', "Muraja'ah"];
  static const _icons = [
    'assets/svg/ikon-beranda.svg',
    'assets/svg/ikon-mushaf.svg',
    'assets/svg/ikon-mic.svg',
    'assets/svg/ikon-murajaah.svg',
  ];

  void _open(int index) => setState(() => _index = index);

  void _openPage(int page) => setState(() {
    _requestedPage = page;
    _index = 1;
  });

  @override
  Widget build(BuildContext context) {
    final pages = [
      BerandaPage(
        services: widget.services,
        refreshToken: _positionRevision,
        onContinue: _openPage,
        onAbout: () => _showAbout(context),
      ),
      MushafPage(
        services: widget.services,
        initialPage: _requestedPage,
        onPageChanged: (_) => setState(() => _positionRevision++),
      ),
      SetoranPage(
        services: widget.services,
        onSessionSaved: () => setState(() => _sessionRevision++),
      ),
      MurajaahPage(
        services: widget.services,
        onOpenPage: _openPage,
        refreshToken: _sessionRevision,
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_labels[_index]),
        actions: [
          IconButton(
            onPressed: () => _showAbout(context),
            icon: const Icon(Icons.info_outline),
            tooltip: 'Tentang dan sumber',
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _open,
        destinations: [
          for (var i = 0; i < _labels.length; i++)
            NavigationDestination(
              icon: SvgPicture.asset(_icons[i], width: 24, height: 24),
              selectedIcon: SvgPicture.asset(
                _icons[i],
                width: 26,
                height: 26,
                colorFilter: const ColorFilter.mode(
                  AppColors.hijauDaun,
                  BlendMode.srcIn,
                ),
              ),
              label: _labels[i],
            ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const AboutPage()));
  }
}

class BerandaPage extends StatefulWidget {
  const BerandaPage({
    required this.services,
    required this.refreshToken,
    required this.onContinue,
    required this.onAbout,
    super.key,
  });

  final AppServices services;
  final int refreshToken;
  final ValueChanged<int> onContinue;
  final VoidCallback onAbout;

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  PosisiBacaan? _posisi;
  String _namaSurah = '';
  int _jumlahSesi = 0;
  double? _skorTerakhir;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void didUpdateWidget(covariant BerandaPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) _muat();
  }

  Future<void> _muat() async {
    try {
      final posisi = await widget.services.user.posisiTerakhir();
      final sesi = await widget.services.user.riwayatSesi(limit: 1);
      var nama = '';
      final ayatId = posisi?.ayatId;
      if (ayatId != null) {
        final ayat = await widget.services.mushaf.ayat(ayatId);
        if (ayat != null) {
          final surah = await widget.services.mushaf.surah(ayat.surah);
          nama = surah?.namaLatin ?? '';
        }
      }
      if (!mounted) return;
      setState(() {
        _posisi = posisi;
        _namaSurah = nama;
        _jumlahSesi = sesi.length;
        _skorTerakhir = sesi.isEmpty ? null : sesi.first.skor;
      });
    } catch (_) {
      // Beranda tetap dapat digunakan saat database pengguna belum siap.
    }
  }

  @override
  Widget build(BuildContext context) {
    final posisi = _posisi;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/svg/logo-muroqib.svg',
              width: 44,
              height: 44,
            ),
            const SizedBox(width: 12),
            const Text('Assalamu’alaikum'),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Muroqib 1.1.0',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text('Mushaf, tasmi’, dan muraja’ah — semuanya lokal.'),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/svg/ikon-pembatas.svg',
                      width: 28,
                      height: 28,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Pembatas terakhir',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  posisi == null
                      ? 'Belum ada bacaan'
                      : (_namaSurah.isEmpty ? 'Mushaf' : _namaSurah),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.tintaHijau,
                  ),
                ),
                Text(
                  posisi == null
                      ? 'Mulai dari halaman 1'
                      : 'Halaman ${posisi.halaman}',
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => widget.onContinue(posisi?.halaman ?? 1),
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(posisi == null ? 'Buka mushaf' : 'Lanjut baca'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: SvgPicture.asset('assets/svg/ikon-semakan.svg', width: 30),
            title: Text(
              _jumlahSesi == 0
                  ? 'Belum ada sesi tasmi’'
                  : 'Sesi tersimpan: $_jumlahSesi',
            ),
            subtitle: Text(
              _skorTerakhir == null
                  ? 'Mulai sesi dari tab Setoran. Hasil dan kesalahan akan tersimpan lokal.'
                  : 'Perkiraan kecocokan sesi terakhir: ${_skorTerakhir!.toStringAsFixed(0)}/100',
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: widget.onAbout,
          icon: const Icon(Icons.info_outline),
          label: const Text('Lihat sumber dan lisensi'),
        ),
      ],
    );
  }
}

class MushafPage extends StatefulWidget {
  const MushafPage({
    required this.services,
    this.initialPage,
    this.onPageChanged,
    super.key,
  });

  final AppServices services;
  final int? initialPage;
  final ValueChanged<int>? onPageChanged;

  @override
  State<MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<MushafPage> {
  late final MushafRepository _repository;
  late Future<HalamanMushaf> _page;
  int _pageNumber = 1;

  @override
  void initState() {
    super.initState();
    _repository = widget.services.mushaf;
    _pageNumber = widget.initialPage ?? 1;
    _page = _repository.halaman(_pageNumber);
    _pulihkanPosisi();
  }

  Future<void> _pulihkanPosisi() async {
    if (widget.initialPage != null) return;
    final posisi = await widget.services.user.posisiTerakhir();
    if (!mounted) return;
    if (posisi != null && posisi.halaman != _pageNumber) {
      _load(posisi.halaman);
    }
  }

  @override
  void didUpdateWidget(covariant MushafPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.initialPage;
    if (next != null && next != oldWidget.initialPage) {
      _load(next);
    }
  }

  void _load(int page) {
    final nomor = page.clamp(1, MushafRepository.jumlahHalaman);
    setState(() {
      _pageNumber = nomor;
      _page = _repository.halaman(nomor);
    });
    widget.services.user.simpanPosisi(halaman: nomor);
    widget.onPageChanged?.call(nomor);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<HalamanMushaf>(
    future: _page,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return _ErrorState(
          message: 'Mushaf tidak dapat dibuka: ${snapshot.error}',
        );
      }
      final data = snapshot.data!;
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
            child: Row(
              children: [
                IconButton(
                  onPressed: _pageNumber > 1
                      ? () => _load(_pageNumber - 1)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                  tooltip: 'Halaman sebelumnya',
                ),
                Expanded(
                  child: Text(
                    'Halaman $_pageNumber dari ${MushafRepository.jumlahHalaman}  •  Juz ${data.juz}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: _pageNumber < MushafRepository.jumlahHalaman
                      ? () => _load(_pageNumber + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                  tooltip: 'Halaman berikutnya',
                ),
                IconButton(
                  onPressed: _search,
                  icon: const Icon(Icons.search),
                  tooltip: 'Cari ayat',
                ),
                IconButton(
                  onPressed: _showBookmarks,
                  icon: const Icon(Icons.bookmarks_outlined),
                  tooltip: 'Penanda',
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.emasTipis, height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                for (final surah in data.surah.where(
                  (s) => data.surahDimulai.contains(s.nomor),
                ))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(
                      surah.namaArab,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.tintaHijau,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                for (final ayah in data.ayat)
                  _AyahTile(
                    ayah: ayah,
                    onTap: () => _showDetail(ayah),
                    onBookmark: () => _bookmark(ayah),
                    onPlay: () => _playAyah(ayah),
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );

  Future<void> _showDetail(Ayat ayah) async {
    final detail = await _repository.detailAyat(ayah.id);
    final surah = await _repository.surah(ayah.surah);
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        maxChildSize: 0.92,
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(
              '${surah?.namaLatin ?? 'Surah'} ${ayah.surah}:${ayah.nomorAyat}',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              ayah.teksArab,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: AppTheme.mushafStyle(fontSize: 26),
            ),
            const SizedBox(height: 16),
            Text(
              'Terjemahan',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              detail.terjemahan.isEmpty ? 'Tidak tersedia.' : detail.terjemahan,
            ),
            if (detail.sumberTerjemahan != null)
              Text(
                detail.sumberTerjemahan!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: 16),
            Text(
              'Tafsir',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(detail.tafsir.isEmpty ? 'Tidak tersedia.' : detail.tafsir),
            if (detail.sumberTafsir != null)
              Text(
                detail.sumberTafsir!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _bookmark(ayah);
              },
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Tandai ayat ini'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _bookmark(Ayat ayah) async {
    await widget.services.user.tambahPenanda(
      ayatId: ayah.id,
      halaman: ayah.halaman,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ayat ${ayah.surah}:${ayah.nomorAyat} ditandai.')),
    );
  }

  Future<void> _playAyah(Ayat ayah) async {
    final audio = widget.services.audio;
    final repository = widget.services.audioRepository;
    if (audio == null || repository == null) return;
    final qari = daftarQari.first;
    final local = await repository.fileLokal(qari: qari, ayahId: ayah.id);
    final file = await local.exists()
        ? local
        : (await repository.unduh(
            qari: qari,
            ayahId: ayah.id,
            onProgress: (fraction) {
              if (mounted) setState(() {});
            },
          )).file;
    await audio.putar(
      ayahId: ayah.id,
      judul: 'Ayat ${ayah.surah}:${ayah.nomorAyat}',
      album: 'Muroqib • ${qari.nama}',
      qari: qari,
      url: repository.urlAyah(qari: qari, ayahId: ayah.id),
      file: file,
    );
  }

  Future<void> _showBookmarks() async {
    final penanda = await widget.services.user.daftarPenanda();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: penanda.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada penanda. Tekan lama ayat untuk menandai.',
                ),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final item in penanda)
                    ListTile(
                      leading: const Icon(Icons.bookmark),
                      title: Text(
                        'Ayat ${item.ayatId} • Halaman ${item.halaman}',
                      ),
                      subtitle: item.catatan == null
                          ? null
                          : Text(item.catatan!),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          await widget.services.user.hapusPenanda(item.id);
                          if (context.mounted) Navigator.pop(context);
                        },
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _load(item.halaman);
                      },
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _search() async {
    final controller = TextEditingController();
    final query = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cari ayat'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Teks Arab tanpa harakat',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Cari'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || query == null || query.trim().isEmpty) return;
    final results = await _repository.cari(query);
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${results.length} hasil'),
        content: SizedBox(
          width: 360,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final result in results.take(10))
                ListTile(
                  title: Text('${result.surah}:${result.nomorAyat}'),
                  subtitle: Text(
                    result.teksArab,
                    textDirection: TextDirection.rtl,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _load(result.halaman);
                  },
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

class _AyahTile extends StatelessWidget {
  const _AyahTile({
    required this.ayah,
    required this.onTap,
    required this.onBookmark,
    required this.onPlay,
  });
  final Ayat ayah;
  final VoidCallback onTap;
  final VoidCallback onBookmark;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      onLongPress: onBookmark,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                '${ayah.teksArab}  ۝${ayah.nomorAyat}',
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: AppTheme.mushafStyle(
                  fontSize: 25,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            IconButton(
              onPressed: onPlay,
              icon: const Icon(Icons.play_circle_outline),
              tooltip: 'Putar murottal',
            ),
          ],
        ),
      ),
    ),
  );
}

class SetoranPage extends StatefulWidget {
  const SetoranPage({required this.services, this.onSessionSaved, super.key});

  final AppServices services;
  final VoidCallback? onSessionSaved;

  @override
  State<SetoranPage> createState() => _SetoranPageState();
}

class _SetoranPageState extends State<SetoranPage> {
  ModelDownloadRepository get _models => widget.services.models;
  MushafRepository get _mushaf => widget.services.mushaf;
  MuroqibRepository get _userRepository => widget.services.user;
  TasmiRecognizer get _recognizer => widget.services.recognizer;
  TasmiSessionController? _session;
  ModelDownloadProgress? _progress;
  String? _error;
  bool _installed = false;
  bool _busy = false;
  List<Surah> _surahs = const [];
  Surah? _surah;
  List<Ayat> _ayatSurah = const [];
  int _mulaiNomor = 1;
  int _jumlah = 3;

  @override
  void initState() {
    super.initState();
    _checkModel();
    _muatSurah();
  }

  Future<void> _muatSurah() async {
    final surahs = await _mushaf.semuaSurah();
    if (!mounted) return;
    setState(() {
      _surahs = surahs;
      _surah = surahs.isEmpty ? null : surahs.first;
    });
    if (_surah != null) await _pilihSurah(_surah!.nomor);
  }

  Future<void> _pilihSurah(int nomor) async {
    Surah? surah;
    for (final item in _surahs) {
      if (item.nomor == nomor) {
        surah = item;
        break;
      }
    }
    final ayat = await _mushaf.ayatSurah(nomor);
    if (!mounted) return;
    setState(() {
      _surah = surah;
      _ayatSurah = ayat;
      _mulaiNomor = 1;
      _jumlah = ayat.isEmpty ? 1 : _jumlah.clamp(1, ayat.length);
    });
  }

  @override
  void dispose() {
    _session?.dispose();
    super.dispose();
  }

  Future<void> _checkModel() async {
    final installed = await _models.isInstalled();
    if (mounted) setState(() => _installed = installed);
  }

  Future<void> _download() async {
    setState(() {
      _busy = true;
      _error = null;
      _progress = null;
    });
    try {
      await _models.download(
        onProgress: (progress) {
          if (mounted) setState(() => _progress = progress);
        },
      );
      if (mounted) {
        setState(() {
          _installed = true;
          _busy = false;
        });
      }
    } on ModelDownloadException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _busy = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = 'Unduhan gagal: $error';
          _busy = false;
        });
      }
    }
  }

  void _cancel() {
    _models.cancel();
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Sesi majelis',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Model semakan berjalan lokal. Model tidak dikirim ke server dan hanya diunduh saat kamu menyiapkannya.',
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.offline_bolt_outlined,
                      color: AppColors.emasTipis,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _installed
                            ? 'Model siap digunakan offline'
                            : 'Siapkan model quran-asr-tiny',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _installed
                      ? 'Berkas model sudah diverifikasi dan tersimpan di penyimpanan privat aplikasi.'
                      : 'Ukuran sekitar 18,9 MB. SHA-256 diverifikasi sebelum model diterima.',
                ),
                if (progress != null && _busy) ...[
                  const SizedBox(height: 14),
                  LinearProgressIndicator(value: progress.fileFraction),
                  const SizedBox(height: 6),
                  Text(
                    '${progress.file} • ${(progress.overallFraction * 100).toStringAsFixed(0)}%',
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (_busy)
                  OutlinedButton.icon(
                    onPressed: _cancel,
                    icon: const Icon(Icons.close),
                    label: const Text('Batalkan'),
                  )
                else if (!_installed)
                  FilledButton.icon(
                    onPressed: _download,
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('Unduh dan verifikasi'),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_surah != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pilih rentang bacaan',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: _surah!.nomor,
                    decoration: const InputDecoration(labelText: 'Surah'),
                    items: [
                      for (final surah in _surahs)
                        DropdownMenuItem(
                          value: surah.nomor,
                          child: Text('${surah.nomor}. ${surah.namaLatin}'),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) _pilihSurah(value);
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: _mulaiNomor,
                          decoration: const InputDecoration(
                            labelText: 'Mulai ayat',
                          ),
                          items: [
                            for (
                              var nomor = 1;
                              nomor <= _ayatSurah.length;
                              nomor++
                            )
                              DropdownMenuItem(
                                value: nomor,
                                child: Text('$nomor'),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _mulaiNomor = value);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: _jumlah,
                          decoration: const InputDecoration(
                            labelText: 'Jumlah ayat',
                          ),
                          items: [
                            for (final jumlah in const [1, 3, 5, 7, 10])
                              if (jumlah <= _ayatSurah.length - _mulaiNomor + 1)
                                DropdownMenuItem(
                                  value: jumlah,
                                  child: Text('$jumlah'),
                                ),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => _jumlah = value);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        FilledButton.icon(
          onPressed: _installed && _surah != null ? _startSession : null,
          icon: const Icon(Icons.mic),
          label: const Text('Mulai tasmi’'),
        ),
        if (!_installed)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(
              'Unduh model sekali; setelah itu semakan berjalan offline.',
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Future<void> _startSession() async {
    final ayat = _ayatSurah
        .where((ayat) => ayat.nomorAyat >= _mulaiNomor)
        .take(_jumlah)
        .toList(growable: false);
    if (ayat.isEmpty) return;
    final controller = TasmiSessionController(
      recognizer: _recognizer,
      repository: _userRepository,
      mushaf: _mushaf,
    );
    _session = controller;
    final surah = _surah!;
    final result = await showModalBottomSheet<HasilTasmi>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _TasmiSessionSheet(
        controller: controller,
        ayatAwalId: ayat.first.id,
        ayatAkhirId: ayat.last.id,
        judul:
            '${surah.namaLatin} ${ayat.first.nomorAyat}–${ayat.last.nomorAyat}',
        ayat: ayat,
      ),
    );
    await controller.dispose();
    _session = null;
    if (!mounted || result == null) return;
    widget.onSessionSaved?.call();
    setState(() {});
  }
}

class _TasmiSessionSheet extends StatefulWidget {
  const _TasmiSessionSheet({
    required this.controller,
    required this.ayatAwalId,
    required this.ayatAkhirId,
    required this.judul,
    required this.ayat,
  });

  final TasmiSessionController controller;
  final int ayatAwalId;
  final int ayatAkhirId;
  final String judul;
  final List<Ayat> ayat;

  @override
  State<_TasmiSessionSheet> createState() => _TasmiSessionSheetState();
}

class _TasmiSessionSheetState extends State<_TasmiSessionSheet> {
  TasmiState _state = const TasmiIdle();
  StreamSubscription<TasmiState>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.controller.states.listen((state) {
      if (mounted) setState(() => _state = state);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _begin() async {
    await widget.controller.mulai(
      ayatAwalId: widget.ayatAwalId,
      ayatAkhirId: widget.ayatAkhirId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    final isRecording = state is TasmiRecording;
    final isProcessing = state is TasmiProcessing || state is TasmiPreparing;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Tasmi’ ${widget.judul}',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Baca dengan suara. Hasil ini menyemak urutan kata, bukan tajwid atau makhraj.',
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final ayat in widget.ayat)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            '${ayat.teksArab} ۝${ayat.nomorAyat}',
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style: AppTheme.mushafStyle(fontSize: 22),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (state is TasmiFailure) ...[
                Text(
                  state.message,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                if (state.permanentlyDenied)
                  TextButton(
                    onPressed: openAppSettings,
                    child: const Text('Buka Pengaturan'),
                  ),
              ],
              if (state is TasmiFinished) _HasilTasmiView(result: state.result),
              if (isProcessing)
                const Center(child: CircularProgressIndicator()),
              if (!isProcessing && state is! TasmiFinished) ...[
                FilledButton.icon(
                  onPressed: isRecording ? widget.controller.berhenti : _begin,
                  icon: Icon(isRecording ? Icons.stop : Icons.mic),
                  label: Text(
                    isRecording ? 'Selesai membaca' : 'Izinkan mic dan mulai',
                  ),
                ),
                if (isRecording)
                  OutlinedButton(
                    onPressed: widget.controller.batalkan,
                    child: const Text('Batalkan sesi'),
                  ),
              ],
              if (state is TasmiFinished)
                FilledButton(
                  onPressed: () => Navigator.pop(context, state.result),
                  child: const Text('Selesai'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HasilTasmiView extends StatelessWidget {
  const _HasilTasmiView({required this.result});
  final HasilTasmi result;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catatan semakan',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Benar ${result.jumlahBenar} • Ragu ${result.jumlahRagu} • Salah ${result.jumlahSalah} • Terlewat ${result.jumlahTerlewat}',
          ),
          Text('Perkiraan kecocokan: ${result.skor.toStringAsFixed(0)}/100'),
          if (result.ayatPerluDiulang.isNotEmpty)
            Text('Ayat untuk diulang: ${result.ayatPerluDiulang.join(', ')}'),
          if (result.tambahan.isNotEmpty)
            Text('Tambahan terdeteksi: ${result.tambahan.length} kata'),
        ],
      ),
    ),
  );
}

class MurajaahPage extends StatefulWidget {
  const MurajaahPage({
    required this.services,
    required this.onOpenPage,
    this.refreshToken = 0,
    super.key,
  });

  final AppServices services;
  final ValueChanged<int> onOpenPage;
  final int refreshToken;

  @override
  State<MurajaahPage> createState() => _MurajaahPageState();
}

class _MurajaahPageState extends State<MurajaahPage> {
  Future<List<_MurajaahItem>>? _due;
  Future<List<RingkasanSesi>>? _riwayat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void didUpdateWidget(covariant MurajaahPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) _muat();
  }

  void _muat() {
    setState(() {
      _due = _muatJadwal();
      _riwayat = widget.services.user.riwayatSesi(limit: 3);
    });
  }

  Future<List<_MurajaahItem>> _muatJadwal() async {
    final jadwal = await widget.services.user.jadwalMurajaah();
    final items = <_MurajaahItem>[];
    for (final item in jadwal) {
      final ayat = await widget.services.mushaf.ayat(item.ayatId);
      final surah = ayat == null
          ? null
          : await widget.services.mushaf.surah(ayat.surah);
      items.add(_MurajaahItem(item, ayat, surah));
    }
    return items;
  }

  Future<void> _selesai(_MurajaahItem item) async {
    await widget.services.user.selesaikanMurajaah(item.jadwal.id);
    if (!mounted) return;
    _muat();
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () async => _muat(),
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Muraja’ah hari ini',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text('Jadwal berasal dari sesi tasmi’ yang tersimpan lokal.'),
        const SizedBox(height: 16),
        FutureBuilder<List<_MurajaahItem>>(
          future: _due,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Text('Gagal memuat jadwal: ${snapshot.error}');
            }
            final items = snapshot.data ?? const [];
            if (items.isEmpty) {
              return Card(
                child: ListTile(
                  leading: SvgPicture.asset(
                    'assets/svg/ikon-murajaah.svg',
                    width: 30,
                  ),
                  title: const Text('Tidak ada yang jatuh tempo'),
                  subtitle: const Text(
                    'Selesaikan satu sesi tasmi’ untuk membuat jadwal ulangan pertama.',
                  ),
                ),
              );
            }
            return Column(
              children: [
                for (final item in items)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.surah?.namaLatin ?? 'Ayat'} • ${item.ayat?.surah ?? '-'}:${item.ayat?.nomorAyat ?? '-'}',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          if (item.ayat != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                item.ayat!.teksArab,
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.right,
                                style: AppTheme.mushafStyle(fontSize: 22),
                              ),
                            ),
                          Text(item.jadwal.alasan),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              FilledButton.tonal(
                                onPressed: item.ayat == null
                                    ? null
                                    : () =>
                                          widget.onOpenPage(item.ayat!.halaman),
                                child: const Text('Buka'),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () => _selesai(item),
                                child: const Text('Tandai selesai'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Text(
          'Sesi terakhir',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        FutureBuilder<List<RingkasanSesi>>(
          future: _riwayat,
          builder: (context, snapshot) {
            final items = snapshot.data ?? const [];
            if (items.isEmpty) return const Text('Belum ada sesi tersimpan.');
            return Column(
              children: [
                for (final sesi in items)
                  Card(
                    child: ListTile(
                      leading: SvgPicture.asset(
                        'assets/svg/ikon-semakan.svg',
                        width: 28,
                      ),
                      title: Text(
                        'Sesi ayat ${sesi.ayatAwalId}–${sesi.ayatAkhirId}',
                      ),
                      subtitle: Text(
                        '${sesi.skor?.toStringAsFixed(0) ?? '-'}/100 • benar ${sesi.kataBenar ?? 0}, salah ${sesi.kataSalah ?? 0}, terlewat ${sesi.kataTerlewat ?? 0}',
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

class _MurajaahItem {
  const _MurajaahItem(this.jadwal, this.ayat, this.surah);
  final JadwalMurajaah jadwal;
  final Ayat? ayat;
  final Surah? surah;
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(message, textAlign: TextAlign.center),
    ),
  );
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tentang dan sumber')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        Text(
          'Muroqib 1.1.0',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        Text(
          'Aplikasi open-source untuk membaca mushaf dan membangun semakan hafalan lokal.',
        ),
        SizedBox(height: 24),
        Text(
          'Sumber yang digunakan',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text(
          '• Teks Uthmani: Tanzil Quran Text, CC BY 3.0.\n'
          '• Font UI: Plus Jakarta Sans, OFL.\n'
          '• Font mushaf: Amiri Quran, OFL.\n'
          '• Mesin tasmi: sherpa-onnx (Apache-2.0) dengan model quran-asr-tiny.\n'
          '• Data halaman dan metadata: dicatat dalam pipeline data repository.',
        ),
        SizedBox(height: 16),
        Text(
          'Model tasmi’',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text(
          'Model tidak dibundel dalam APK. Model diunduh sekali saat pertama digunakan, '
          'diperiksa SHA-256-nya, lalu disimpan privat di perangkat. Setelah itu semakan '
          'berjalan offline tanpa mengunggah rekaman suara.',
        ),
        SizedBox(height: 16),
        Text(
          'Catatan lisensi',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text(
          'Terjemahan dan tafsir Kemenag masih berstatus verifikasi izin redistribusi. '
          'Preview ini bukan rilis publik final sampai status tersebut terselesaikan.',
        ),
        SizedBox(height: 16),
        Text(
          'Tidak ada akun, iklan, analytics, atau sinkronisasi cloud pada preview ini.',
        ),
      ],
    ),
  );
}
