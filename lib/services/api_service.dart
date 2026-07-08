import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  //  Change selon environnement
 // static const String baseUrl = 'http://localhost:3000/api'; // Chrome
  // static const String baseUrl = 'http://10.0.2.2:3000/api'; // Émulateur Android
   static const String baseUrl = 'http://10.73.238.158:3000/api'; // Vrai téléphone

  static String? _token;

  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final h = {'Content-Type': 'application/json'};
    if (auth) {
      _token ??= (await SharedPreferences.getInstance()).getString('auth_token');
      if (_token != null) h['Authorization'] = 'Bearer $_token';
    }
    return h;
  }

  static Map<String, dynamic> _parse(http.Response res) {
    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    throw ApiException(body['message'] ?? 'Erreur serveur', res.statusCode);
  }

  static Future<void> sauvegarderSession(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    _token = data['token'];
    await prefs.setString('auth_token', data['token'] ?? '');
    final u = data['utilisateur'] ?? {};
    await prefs.setString('user_role', u['role'] ?? '');
    await prefs.setString('user_nom', u['nom'] ?? '');
    await prefs.setString('user_prenom', u['prenom'] ?? '');
    await prefs.setString('user_email', u['email'] ?? '');
    await prefs.setString('user_id', u['_id'] ?? '');
    final ent = u['entreprise'];
    if (ent is Map) {
      await prefs.setString('entreprise_nom', ent['nom'] ?? '');
      await prefs.setString('entreprise_id', ent['_id'] ?? '');
    }
    await prefs.setBool('is_first_launch', false);
  }

  static Future<void> clearSession() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    for (final k in ['auth_token','user_role','user_nom','user_prenom','user_email','user_id','entreprise_nom','entreprise_id']) {
      await prefs.remove(k);
    }
  }

  // ── AUTH 
  static Future<Map<String, dynamic>> creerEntreprise(Map<String, dynamic> d) async {
    final res = await http.post(Uri.parse('$baseUrl/auth/creer-entreprise'),
        headers: await _headers(), body: jsonEncode(d));
    final data = _parse(res);
    await sauvegarderSession(data);
    return data;
  }

  static Future<Map<String, dynamic>> login(String email, String mdp) async {
    final res = await http.post(Uri.parse('$baseUrl/auth/login'),
        headers: await _headers(),
        body: jsonEncode({'email': email, 'motDePasse': mdp}));
    final data = _parse(res);
    await sauvegarderSession(data);
    return data;
  }

  static Future<void> logout() async {
    try {
      await http.post(Uri.parse('$baseUrl/auth/logout'), headers: await _headers(auth: true));
    } catch (_) {}
    await clearSession();
  }

  // ── EMPLOYÉS ──
  static Future<Map<String, dynamic>> getEmployes({String? search}) async {
    var url = '$baseUrl/utilisateurs';
    if (search != null && search.isNotEmpty) url += '?search=$search';
    final res = await http.get(Uri.parse(url), headers: await _headers(auth: true));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> creerEmploye(Map<String, dynamic> d) async {
    final res = await http.post(Uri.parse('$baseUrl/utilisateurs'),
        headers: await _headers(auth: true), body: jsonEncode(d));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> supprimerEmploye(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/utilisateurs/$id'),
        headers: await _headers(auth: true));
    return _parse(res);
  }

  // ── POINTAGES ──
  static Future<Map<String, dynamic>> pointer({
    required String siteId,
    required String type,
    double? latitude,
    double? longitude,
  }) async {
    final body = {'siteId': siteId, 'type': type};
    if (latitude != null) body['latitude'] = latitude.toString();
    if (longitude != null) body['longitude'] = longitude.toString();
    final res = await http.post(Uri.parse('$baseUrl/pointages/pointer'),
        headers: await _headers(auth: true), body: jsonEncode(body));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> getPointagesAujourdhui() async {
    final res = await http.get(Uri.parse('$baseUrl/pointages/aujourd-hui'),
        headers: await _headers(auth: true));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> getMonHistorique() async {
    final res = await http.get(Uri.parse('$baseUrl/pointages/mon-historique'),
        headers: await _headers(auth: true));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> saisieManuelle(Map<String, dynamic> d) async {
    final res = await http.post(Uri.parse('$baseUrl/pointages/manuel'),
        headers: await _headers(auth: true), body: jsonEncode(d));
    return _parse(res);
  }

  // ── RAPPORTS ──
  static Future<Map<String, dynamic>> getStats({String periode = 'semaine', String? site, String? dept}) async {
    var url = '$baseUrl/rapports/stats?periode=$periode';
    if (site != null) url += '&site=$site';
    if (dept != null) url += '&departement=$dept';
    final res = await http.get(Uri.parse(url), headers: await _headers(auth: true));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> getTopDepts() async {
    final res = await http.get(Uri.parse('$baseUrl/rapports/top-departements'),
        headers: await _headers(auth: true));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> getEvolution({String periode = 'semaine'}) async {
    final res = await http.get(Uri.parse('$baseUrl/rapports/evolution?periode=$periode'),
        headers: await _headers(auth: true));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> getAlertes() async {
    final res = await http.get(Uri.parse('$baseUrl/rapports/alertes'),
        headers: await _headers(auth: true));
    return _parse(res);
  }

  // ── SITES ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getSites() async {
    final res = await http.get(Uri.parse('$baseUrl/sites'), headers: await _headers(auth: true));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> creerSite(Map<String, dynamic> d) async {
    final res = await http.post(Uri.parse('$baseUrl/sites'),
        headers: await _headers(auth: true), body: jsonEncode(d));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> supprimerSite(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/sites/$id'),
        headers: await _headers(auth: true));
    return _parse(res);
  }

  // ── DÉPARTEMENTS ──────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getDepartements() async {
    final res = await http.get(Uri.parse('$baseUrl/departements'), headers: await _headers(auth: true));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> creerDepartement(Map<String, dynamic> d) async {
    final res = await http.post(Uri.parse('$baseUrl/departements'),
        headers: await _headers(auth: true), body: jsonEncode(d));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> supprimerDepartement(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/departements/$id'),
        headers: await _headers(auth: true));
    return _parse(res);
  }

  // ── HORAIRES ──────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getHoraires() async {
    final res = await http.get(Uri.parse('$baseUrl/horaires'), headers: await _headers(auth: true));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> creerHoraire(Map<String, dynamic> d) async {
    final res = await http.post(Uri.parse('$baseUrl/horaires'),
        headers: await _headers(auth: true), body: jsonEncode(d));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> supprimerHoraire(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/horaires/$id'),
        headers: await _headers(auth: true));
    return _parse(res);
  }
}

class ApiException implements Exception {
  final String message;
  final int code;
  ApiException(this.message, this.code);
  @override String toString() => message;
}