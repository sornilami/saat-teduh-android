import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'backend.dart';

const projectUrl = 'https://fywfazpidfpqivvjyzgy.supabase.co';
// Masukkan publishable/anon key Supabase milik proyek di bawah ini.
const publishableKey = 'sb_publishable_K4tuZ-87Lrt-R603IqbKmQ_rtQNjr6E';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: projectUrl, anonKey: publishableKey);
  runApp(const SaatTeduhApp());
}

class SaatTeduhApp extends StatelessWidget {
  const SaatTeduhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAAT TEDUH bersama SORNI LAMI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF65B7E8)),
        scaffoldBackgroundColor: const Color(0xFFF4FAFE),
        useMaterial3: true,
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
  Map<String, dynamic>? devotion;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadDevotion();
  }

  Future<void> loadDevotion() async {
    try {
      final data = await Backend.todayDevotion();
      if (mounted) setState(() { devotion = data; loading = false; });
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SAAT TEDUH'),
        actions: [
          IconButton(
            tooltip: 'Admin',
            icon: const Icon(Icons.admin_panel_settings_outlined),
            onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AdminLoginPage())),
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadDevotion,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Bertumbuh dalam Firman, dikuatkan dalam doa, dan berjalan bersama Tuhan.',
              style: TextStyle(color: Color(0xFF397CA8), fontSize: 15)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFDDF3FF), Colors.white]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: loading
                ? const Center(child: CircularProgressIndicator())
                : devotion == null
                  ? const Text('Renungan hari ini belum tersedia. Silakan kembali lagi nanti.')
                  : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('RENUNGAN HARI INI', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF397CA8))),
                      const SizedBox(height: 12),
                      Text(devotion!['title']?.toString() ?? '', style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Text(devotion!['bible_reference']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Text(devotion!['bible_text']?.toString() ?? ''),
                      const Divider(height: 28),
                      Text(devotion!['quote']?.toString() ?? '', style: const TextStyle(fontStyle: FontStyle.italic)),
                      const SizedBox(height: 12),
                      Text(devotion!['body']?.toString() ?? ''),
                    ]),
            ),
            const SizedBox(height: 18),
            const _FeatureTile(icon: Icons.menu_book, title: 'Alkitab Online', subtitle: 'Ruang untuk membaca Firman Tuhan'),
            const _FeatureTile(icon: Icons.quiz_outlined, title: 'Kuis Alkitab', subtitle: 'Uji dan tambah pemahaman Alkitab'),
            const _FeatureTile(icon: Icons.favorite_border, title: 'Favorit & Jurnal Doa', subtitle: 'Simpan ayat dan catatan doa'),
            const SizedBox(height: 20),
            const Center(child: Text('SAAT TEDUH bersama SORNI LAMI', style: TextStyle(color: Colors.blueGrey))),
          ],
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _FeatureTile({required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    child: ListTile(leading: Icon(icon, color: const Color(0xFF3988B8)), title: Text(title), subtitle: Text(subtitle)),
  );
}

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});
  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;
  String? error;

  Future<void> login() async {
    setState(() { busy = true; error = null; });
    try {
      await Backend.signIn(email.text.trim(), password.text);
      final admin = await Backend.isAdmin();
      if (!admin) {
        await Backend.signOut();
        throw Exception('Akun ini belum memiliki hak akses admin.');
      }
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminPage()));
    } catch (e) {
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() { email.dispose(); password.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Login Admin')),
    body: ListView(padding: const EdgeInsets.all(24), children: [
      const Icon(Icons.lock_outline, size: 54, color: Color(0xFF3988B8)),
      const SizedBox(height: 18),
      const Text('Masuk sebagai Admin', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 18),
      TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
      if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: Colors.red))),
      const SizedBox(height: 18),
      FilledButton(onPressed: busy ? null : login, child: Text(busy ? 'Memproses...' : 'Masuk')),
    ]),
  );
}

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});
  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  List<Map<String, dynamic>> rows = [];
  bool busy = true;

  @override
  void initState() { super.initState(); refresh(); }

  Future<void> refresh() async {
    try { rows = await Backend.adminDevotions(); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat: $e'))); }
    if (mounted) setState(() => busy = false);
  }

  Future<void> edit([Map<String, dynamic>? row]) async {
    final title = TextEditingController(text: row?['title']?.toString() ?? '');
    final date = TextEditingController(text: row?['devotion_date']?.toString() ?? DateTime.now().toIso8601String().substring(0,10));
    final reference = TextEditingController(text: row?['bible_reference']?.toString() ?? '');
    final bible = TextEditingController(text: row?['bible_text']?.toString() ?? '');
    final quote = TextEditingController(text: row?['quote']?.toString() ?? '');
    final body = TextEditingController(text: row?['body']?.toString() ?? '');
    bool published = row?['published'] == true;
    final formKey = GlobalKey<FormState>();

    await showDialog(context: context, builder: (dialogContext) => StatefulBuilder(builder: (context, setDialog) =>
      AlertDialog(
        title: Text(row == null ? 'Buat Renungan' : 'Edit Renungan'),
        content: SizedBox(width: 500, child: SingleChildScrollView(child: Form(key: formKey, child: Column(children: [
          TextFormField(controller: title, decoration: const InputDecoration(labelText: 'Judul'), validator: (v) => v == null || v.trim().isEmpty ? 'Judul wajib diisi' : null),
          TextFormField(controller: date, decoration: const InputDecoration(labelText: 'Tanggal (YYYY-MM-DD)')),
          TextFormField(controller: reference, decoration: const InputDecoration(labelText: 'Referensi Alkitab')),
          TextFormField(controller: bible, decoration: const InputDecoration(labelText: 'Teks Alkitab'), maxLines: 3),
          TextFormField(controller: quote, decoration: const InputDecoration(labelText: 'Kutipan'), maxLines: 2),
          TextFormField(controller: body, decoration: const InputDecoration(labelText: 'Isi renungan'), maxLines: 6),
          SwitchListTile(title: const Text('Terbitkan sekarang'), value: published, onChanged: (v) => setDialog(() => published = v)),
        ])))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
          FilledButton(onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            try {
              await Backend.saveDevotion({
                if (row?['id'] != null) 'id': row!['id'],
                'title': title.text.trim(), 'devotion_date': date.text.trim(),
                'bible_reference': reference.text.trim(), 'bible_text': bible.text.trim(),
                'quote': quote.text.trim(), 'body': body.text.trim(), 'published': published,
              });
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              await refresh();
            } catch (e) {
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
            }
          }, child: const Text('Simpan')),
        ],
      )));
    for (final c in [title,date,reference,bible,quote,body]) { c.dispose(); }
  }

  Future<void> remove(dynamic id) async {
    final yes = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Hapus renungan?'), content: const Text('Renungan ini akan dihapus.'),
      actions: [TextButton(onPressed: () => Navigator.pop(c,false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(c,true), child: const Text('Hapus'))]));
    if (yes == true) { await Backend.deleteDevotion(id); await refresh(); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Dashboard Admin'), actions: [
      IconButton(icon: const Icon(Icons.logout), onPressed: () async { await Backend.signOut(); if (mounted) Navigator.pop(context); })
    ]),
    floatingActionButton: FloatingActionButton.extended(onPressed: () => edit(), icon: const Icon(Icons.add), label: const Text('Renungan Baru')),
    body: busy ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
      onRefresh: refresh,
      child: rows.isEmpty ? const Center(child: Text('Belum ada renungan. Tekan Renungan Baru untuk mulai.')) :
      ListView.builder(padding: const EdgeInsets.all(12), itemCount: rows.length, itemBuilder: (context, i) {
        final r = rows[i];
        return Card(child: ListTile(
          title: Text(r['title']?.toString() ?? 'Tanpa judul'),
          subtitle: Text('${r['devotion_date'] ?? ''} • ${r['published'] == true ? 'Terbit' : 'Draft'}'),
          trailing: PopupMenuButton<String>(onSelected: (v) => v == 'edit' ? edit(r) : remove(r['id']), itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Hapus')),
          ]),
        ));
      }),
    ),
  );
}
