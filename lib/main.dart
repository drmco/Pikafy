import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

const storage = FlutterSecureStorage();
const bg = Color(0xFF111317);
const accent = Color(0xFF9FC7FF);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const IPodApp());
}

class IPodApp extends StatelessWidget {
  const IPodApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'iPod',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.dark),
    ),
    home: const IPodHome(),
  );
}

class Track {
  final String id, title, artist, thumbnail;
  const Track(this.id, this.title, this.artist, this.thumbnail);
}

class YouTubeMusic {
  static Future<List<Track>> search(String query, String key) async {
    final uri = Uri.https('youtube.googleapis.com', '/youtube/v3/search', {
      'part': 'snippet', 'q': '$query music', 'type': 'video',
      'videoCategoryId': '10', 'videoEmbeddable': 'true',
      'maxResults': '18', 'key': key,
    });
    final response = await http.get(uri);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw Exception(data['error']?['message'] ?? 'YouTube search failed.');
    }
    return (data['items'] as List? ?? []).map((raw) {
      final item = raw as Map<String, dynamic>;
      final snippet = item['snippet'] as Map<String, dynamic>;
      final id = (item['id'] as Map<String, dynamic>)['videoId']?.toString() ?? '';
      final thumbs = snippet['thumbnails'] as Map<String, dynamic>? ?? {};
      final thumb = (thumbs['medium'] ?? thumbs['default'] ?? {}) as Map<String, dynamic>;
      return Track(id, snippet['title']?.toString() ?? 'Unknown',
        snippet['channelTitle']?.toString() ?? '', thumb['url']?.toString() ?? '');
    }).where((t) => t.id.isNotEmpty).toList();
  }
}

class IPodHome extends StatefulWidget {
  const IPodHome({super.key});
  @override
  State<IPodHome> createState() => _IPodHomeState();
}

class _IPodHomeState extends State<IPodHome> {
  final searchController = TextEditingController();
  String apiKey = '', error = '';
  List<Track> tracks = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    storage.read(key: 'youtube_api_key').then((v) {
      if (mounted) setState(() => apiKey = v ?? '');
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> configureKey() async {
    final controller = TextEditingController(text: apiKey);
    final value = await showDialog<String>(context: context, builder: (context) =>
      AlertDialog(
        title: const Text('YouTube API setup'),
        content: TextField(controller: controller, obscureText: true,
          decoration: const InputDecoration(labelText: 'YouTube Data API v3 key')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Save')),
        ],
      ));
    controller.dispose();
    if (value == null) return;
    await storage.write(key: 'youtube_api_key', value: value);
    if (mounted) setState(() { apiKey = value; error = ''; });
  }

  Future<void> search() async {
    final q = searchController.text.trim();
    if (q.isEmpty) return;
    if (apiKey.isEmpty) {
      setState(() => error = 'Add your YouTube API key using the settings button.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() { loading = true; error = ''; tracks = []; });
    try {
      final found = await YouTubeMusic.search(q, apiKey);
      if (mounted) setState(() => tracks = found);
      if (found.isEmpty && mounted) setState(() => error = 'No music-category results found.');
    } catch (e) {
      if (mounted) setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> openTrack(Track track) async {
    final uri = Uri.parse('https://www.youtube.com/watch?v=' + track.id);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      appBar: AppBar(
        title: const Text('iPod', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.4)),
        actions: [IconButton(tooltip: 'API settings', onPressed: configureKey, icon: const Icon(Icons.settings_outlined))],
      ),
      body: SafeArea(child: LayoutBuilder(builder: (context, constraints) {
        final compact = constraints.maxHeight < 700 || width < 390;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
          child: Column(children: [
            const SizedBox(height: 8),
            Center(child: SizedBox(width: width < 370 ? 270 : 310, child: const IPodDevice())),
            const SizedBox(height: 18),
            const EarphonesIllustration(),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFF20242B),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: .08))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.library_music_rounded, color: accent),
                  const SizedBox(width: 9),
                  const Expanded(child: Text('MUSIC LIBRARY', style: TextStyle(fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w800))),
                  Text('${tracks.length} RESULTS', style: const TextStyle(fontSize: 10, color: Colors.white54)),
                ]),
                const SizedBox(height: 14),
                TextField(controller: searchController, textInputAction: TextInputAction.search,
                  onSubmitted: (_) => search(),
                  decoration: InputDecoration(hintText: 'Search a song or artist',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(onPressed: search, icon: const Icon(Icons.arrow_forward_rounded)),
                    filled: true, fillColor: const Color(0xFF12151A),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))),
                if (loading) const Padding(padding: EdgeInsets.only(top: 14), child: LinearProgressIndicator()),
                if (error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12),
                  child: Text(error, style: const TextStyle(color: Color(0xFFFFB7A8), fontSize: 12))),
                if (tracks.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  for (final track in tracks.take(compact ? 5 : 8))
                    ListTile(contentPadding: EdgeInsets.zero,
                      leading: ClipRRect(borderRadius: BorderRadius.circular(9),
                        child: track.thumbnail.isEmpty ? const SizedBox(width: 48, height: 48, child: Icon(Icons.music_note))
                          : Image.network(track.thumbnail, width: 48, height: 48, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox(width: 48, height: 48, child: Icon(Icons.music_note)))),
                      title: Text(track.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      subtitle: Text(track.artist, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: Colors.white54)),
                      trailing: IconButton(onPressed: () => openTrack(track),
                        icon: const Icon(Icons.play_circle_fill_rounded, color: accent))),
                ] else if (!loading && error.isEmpty)
                  const Padding(padding: EdgeInsets.symmetric(vertical: 18),
                    child: Text('Search to fill your music library.', style: TextStyle(color: Colors.white54, fontSize: 12))),
                const SizedBox(height: 4),
                const Text('Search uses YouTube music-category results. Playback opens the official YouTube app or website.',
                  style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.5)),
              ]),
            ),
            const SizedBox(height: 14),
            const Text('A classic player-inspired companion. Search and browse music from your device.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11)),
          ]),
        );
      })),
    );
  }
}

class IPodDevice extends StatelessWidget {
  const IPodDevice({super.key});
  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: .665,
    child: Container(
      padding: const EdgeInsets.fromLTRB(15, 16, 15, 17),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFFF5F6F7), Color(0xFF9DA3AA), Color(0xFFE7E9EB), Color(0xFF777E86)]),
        border: Border.all(color: const Color(0xFFF9FAFB), width: 1.4),
        boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 28, offset: Offset(0, 18)),
          BoxShadow(color: Colors.white24, blurRadius: 5, offset: Offset(-2, -2))],
      ),
      child: Column(children: [
        const SizedBox(height: 2),
        Row(children: [
          Container(width: 5, height: 5, decoration: const BoxDecoration(color: Color(0xFF34383D), shape: BoxShape.circle)),
          const Spacer(),
          const Text('iPod', style: TextStyle(color: Color(0xFF3B4148), fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
          const Spacer(),
          const Icon(Icons.wifi, color: Color(0xFF454B52), size: 15),
        ]),
        const SizedBox(height: 12),
        Expanded(child: Container(
          width: double.infinity, padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFF111A20), borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF59616A), width: 2),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 7, offset: Offset(0, 3))]),
          child: ClipRRect(borderRadius: BorderRadius.circular(3), child: Container(
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFFDCE8EA), Color(0xFF9EB5BE), Color(0xFFE5E9E4)])),
            child: Column(children: [
              Container(height: 25, color: const Color(0xFF26343D),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: const Row(children: [
                  Text('MUSIC', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                  Spacer(), Icon(Icons.battery_5_bar_rounded, color: Colors.white, size: 14)])),
              Expanded(child: Padding(padding: const EdgeInsets.all(10), child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Now Playing', style: TextStyle(color: Color(0xFF1C2B34), fontSize: 10, fontWeight: FontWeight.w800)),
                  const Spacer(),
                  Center(child: Container(width: 76, height: 76,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(8),
                      gradient: const LinearGradient(colors: [Color(0xFF435D6C), Color(0xFF1B2934)]),
                      boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 7, offset: Offset(0, 3))]),
                    child: const Icon(Icons.music_note_rounded, color: Colors.white70, size: 43))),
                  const SizedBox(height: 8),
                  const Center(child: Text('Your music', style: TextStyle(color: Color(0xFF172832), fontSize: 11, fontWeight: FontWeight.w900))),
                  const Center(child: Text('Search to discover tracks', style: TextStyle(color: Color(0xFF334852), fontSize: 8))),
                  const Spacer(),
                  Row(children: [
                    Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFF304C5B), shape: BoxShape.circle)),
                    const SizedBox(width: 5), Expanded(child: Container(height: 2, color: const Color(0xFF607B86))),
                    const SizedBox(width: 5), const Text('0:00', style: TextStyle(color: Color(0xFF30434D), fontSize: 7)),
                  ]),
                ],
              ))),
            ]),
          )),
        )),
        const SizedBox(height: 17),
        const ClickWheel(),
        const SizedBox(height: 3),
      ]),
    ),
  );
}

class ClickWheel extends StatelessWidget {
  const ClickWheel({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(width: 178, height: 178,
    child: Container(
      decoration: BoxDecoration(shape: BoxShape.circle,
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFFFDFDFD), Color(0xFFBEC3C9), Color(0xFFF7F8F9), Color(0xFF9299A1)]),
        border: Border.all(color: const Color(0xFF7D858D), width: 1),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 7, offset: Offset(0, 4)),
          BoxShadow(color: Colors.white54, blurRadius: 3, offset: Offset(-2, -2))]),
      child: Stack(alignment: Alignment.center, children: [
        const Positioned(top: 13, child: Icon(Icons.menu_rounded, color: Color(0xFF555D65), size: 18)),
        const Positioned(left: 13, child: Icon(Icons.skip_previous_rounded, color: Color(0xFF555D65), size: 19)),
        const Positioned(right: 13, child: Icon(Icons.skip_next_rounded, color: Color(0xFF555D65), size: 19)),
        const Positioned(bottom: 13, child: Icon(Icons.play_arrow_rounded, color: Color(0xFF555D65), size: 20)),
        Container(width: 68, height: 68, decoration: BoxDecoration(shape: BoxShape.circle,
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFFE4E7EA), Color(0xFFADB4BC)]),
          border: Border.all(color: const Color(0xFF8F969E), width: 1),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))]),
          child: const Center(child: Text('OK', style: TextStyle(color: Color(0xFF59616A), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)))),
      ]),
    ));
}

class EarphonesIllustration extends StatelessWidget {
  const EarphonesIllustration({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(height: 92, width: 260, child: CustomPaint(painter: EarphonesPainter()));
}

class EarphonesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cable = Paint()..color = const Color(0xFFDFE3E7)..style = PaintingStyle.stroke..strokeWidth = 2.3..strokeCap = StrokeCap.round;
    final shade = Paint()..color = const Color(0xFF050607)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final shell = Paint()..shader = const LinearGradient(colors: [Color(0xFFFFFFFF), Color(0xFFB9C0C8), Color(0xFFF4F5F6)]).createShader(const Rect.fromLTWH(0,0,40,40));
    final dark = Paint()..color = const Color(0xFF717982);
    final path = Path()..moveTo(105,28)..cubicTo(86,48,87,63,105,74)..cubicTo(123,87,146,80,154,68)..cubicTo(166,50,183,53,191,70)..cubicTo(198,83,217,83,226,75);
    canvas.drawPath(path, cable);
    final left = Rect.fromCenter(center: const Offset(91,25), width: 25, height: 34);
    final right = Rect.fromCenter(center: const Offset(226,71), width: 25, height: 34);
    canvas.drawOval(left.shift(const Offset(1,3)), shade);
    canvas.drawOval(right.shift(const Offset(1,3)), shade);
    canvas.drawOval(left, shell);
    canvas.drawOval(right, shell);
    canvas.drawOval(Rect.fromCenter(center: const Offset(91,27), width: 9, height: 15), dark);
    canvas.drawOval(Rect.fromCenter(center: const Offset(226,73), width: 9, height: 15), dark);
    canvas.drawCircle(const Offset(91,27), 3, Paint()..color = const Color(0xFF20252A));
    canvas.drawCircle(const Offset(226,73), 3, Paint()..color = const Color(0xFF20252A));
    canvas.drawPath(Path()..moveTo(105,74)..cubicTo(99,80,96,84,94,88), cable);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(87,83,9,8), const Radius.circular(2)), Paint()..color = const Color(0xFFBFC5CB));
    canvas.drawRect(const Rect.fromLTWH(89,89,5,3), Paint()..color = const Color(0xFF777F88));
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
