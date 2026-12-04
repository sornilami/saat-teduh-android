import 'package:supabase_flutter/supabase_flutter.dart';

class Backend {
  static final client = Supabase.instance.client;

  static Future<Map<String, dynamic>?> todayDevotion() async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final row = await client.from('daily_devotions').select()
      .eq('devotion_date', today).eq('published', true).maybeSingle();
    return row;
  }

  static Future<void> signIn(String email, String password) async {
    await client.auth.signInWithPassword(email: email, password: password);
  }

  static Future<void> signOut() async => client.auth.signOut();

  static Future<bool> isAdmin() async {
    final user = client.auth.currentUser;
    if (user == null) return false;
    final row = await client.from('profiles').select('role').eq('id', user.id).maybeSingle();
    return row?['role'] == 'admin';
  }

  static Future<List<Map<String, dynamic>>> adminDevotions() async {
    final data = await client.from('daily_devotions').select().order('devotion_date', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  static Future<void> saveDevotion(Map<String, dynamic> data) async {
    if (data['id'] == null) {
      await client.from('daily_devotions').insert(data);
    } else {
      final id = data.remove('id');
      await client.from('daily_devotions').update(data).eq('id', id);
    }
  }

  static Future<void> deleteDevotion(dynamic id) async {
    await client.from('daily_devotions').delete().eq('id', id);
  }
}
