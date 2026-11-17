import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Adresse du backend (PC sur le même réseau que le téléphone).
const apiBase = String.fromEnvironment('API_BASE', defaultValue: 'http://127.0.0.1:8000');

class ApiException implements Exception {
  final String message;
  final int? status;
  ApiException(this.message, [this.status]);
  @override
  String toString() => message;
}

/// Contenu du QR code remis aux parents à l'inscription de leur enfant :
/// {"v":1,"server":"https://…","login":"…","password":"…"}.
class QrAcces {
  final String server;
  final String login;
  final String password;
  QrAcces(this.server, this.login, this.password);

  /// Retourne null si le texte n'est pas un QR d'accès valide.
  static QrAcces? parse(String? raw) {
    if (raw == null) return null;
    try {
      final d = jsonDecode(raw);
      if (d is! Map || d['v'] != 1) return null;
      final server = (d['server'] as String?)?.trim().replaceAll(RegExp(r'/+$'), '');
      final login = d['login'] as String?;
      final password = d['password'] as String?;
      final uri = server == null ? null : Uri.tryParse(server);
      if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) return null;
      if (login == null || login.isEmpty || password == null || password.isEmpty) return null;
      return QrAcces(server!, login, password);
    } catch (_) {
      return null;
    }
  }
}

class Api {
  /// Adresse du backend : celle du dernier QR code scanné, sinon [apiBase].
  static String base = apiBase;
  static String? _access;
  static String? _refresh;
  static String? role;

  static Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    _access = p.getString('access');
    _refresh = p.getString('refresh');
    role = p.getString('role');
    base = p.getString('server') ?? apiBase;
  }

  static bool get loggedIn => _access != null;

  static Future<void> logout() async {
    _access = _refresh = null;
    final p = await SharedPreferences.getInstance();
    await p.remove('access');
    await p.remove('refresh');
    await p.remove('role');
    role = null;
  }

  /// Connexion avec le contenu d'un QR code : adopte l'adresse du backend du QR
  /// (conservée seulement si la connexion réussit).
  static Future<void> loginWithQr(QrAcces qr) async {
    final ancienne = base;
    base = qr.server;
    try {
      await login(qr.login, qr.password);
    } catch (_) {
      base = ancienne;
      rethrow;
    }
    final p = await SharedPreferences.getInstance();
    await p.setString('server', base);
  }

  static Future<void> login(String email, String password) async {
    final r = await http
        .post(Uri.parse('$base/api/auth/login/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}))
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) {
      throw ApiException('login', r.statusCode);
    }
    final d = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    final tokens = (d['tokens'] ?? d) as Map<String, dynamic>;
    _access = tokens['access'] as String;
    _refresh = tokens['refresh'] as String;
    final p = await SharedPreferences.getInstance();
    await p.setString('access', _access!);
    await p.setString('refresh', _refresh!);
    role = (d['user'] as Map?)?['role'] as String?;
    if (role != null) await p.setString('role', role!);
  }

  static Future<bool> _refreshToken() async {
    if (_refresh == null) return false;
    final r = await http.post(Uri.parse('$base/api/auth/refresh/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh': _refresh}));
    if (r.statusCode != 200) return false;
    _access = (jsonDecode(r.body) as Map)['access'] as String;
    final p = await SharedPreferences.getInstance();
    await p.setString('access', _access!);
    return true;
  }

  static Future<dynamic> post(String path, {Object? body}) =>
      get(path, post: true, body: body);

  static Future<dynamic> get(String path, {bool post = false, Object? body}) async {
    Future<http.Response> call() {
      final uri = Uri.parse('$base$path');
      final h = {
        'Authorization': 'Bearer $_access',
        if (body != null) 'Content-Type': 'application/json',
      };
      final f = post
          ? http.post(uri, headers: h, body: body == null ? null : jsonEncode(body))
          : http.get(uri, headers: h);
      return f.timeout(const Duration(seconds: 15));
    }
    var r = await call();
    if (r.statusCode == 401 && await _refreshToken()) r = await call();
    if (r.statusCode == 401) {
      await logout();
      throw ApiException('session', 401);
    }
    if (r.statusCode == 403) throw ApiException('forbidden', 403);
    if (r.statusCode == 204) return null;
    if (r.statusCode != 200 && r.statusCode != 201) throw ApiException('http', r.statusCode);
    return jsonDecode(utf8.decode(r.bodyBytes));
  }
}
