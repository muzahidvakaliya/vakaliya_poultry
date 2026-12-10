import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_client.dart';
import '../../data/models/user_model.dart';
import '../widgets/auth_image.dart';

/// Who is logged in, and the server the app talks to.
/// Only the login token, the user's name and the server address are kept on the phone;
/// all farm data stays on the server.
class AuthState extends ChangeNotifier {
  AuthState({http.Client? httpClient}) : _httpClient = httpClient;

  static const _kToken = 'auth_token';
  static const _kUser = 'auth_user';
  static const _kServer = 'server_url';

  final http.Client? _httpClient;
  late ApiClient api;

  bool ready = false;
  UserModel? user;

  bool get loggedIn => user != null && api.token != null;
  String get serverUrl => api.baseUrl;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    api = ApiClient(
      baseUrl: prefs.getString(_kServer) ?? ApiClient.defaultBaseUrl,
      httpClient: _httpClient,
    );
    api.onUnauthorized = () => logout();
    api.token = prefs.getString(_kToken);
    final cached = prefs.getString(_kUser);
    if (api.token != null && cached != null) {
      try {
        user = UserModel.fromJson(jsonDecode(cached) as Map<String, dynamic>);
      } catch (_) {
        user = null;
      }
      // Refresh the profile; an expired login sends the user back to the login screen.
      try {
        final me = await api.get('/users/me') as Map<String, dynamic>;
        await _store(api.token!, me);
      } on ApiException catch (e) {
        if (e.isUnauthorized) await _clear();
        // Offline: keep the cached user, screens will show "cannot reach the server".
      }
    }
    ready = true;
    notifyListeners();
  }

  Future<void> setServerUrl(String url) async {
    api.baseUrl = ApiClient.normalizeBaseUrl(url);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kServer, api.baseUrl);
    notifyListeners();
  }

  Future<void> login(String username, String password) async {
    final res = await api.post('/users/login', {'username': username.trim(), 'password': password})
        as Map<String, dynamic>;
    await _store(res['token'] as String, res['user'] as Map<String, dynamic>);
  }

  Future<void> register({
    required String firstName,
    String? lastName,
    required String phoneNumber,
    String? email,
    required String password,
  }) async {
    final res = await api.post('/users/register', {
      'firstName': firstName.trim(),
      'lastName': lastName?.trim(),
      'phoneNumber': phoneNumber.trim(),
      if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
      'password': password,
    }) as Map<String, dynamic>;
    await _store(res['token'] as String, res['user'] as Map<String, dynamic>);
  }

  /// Uploads a new profile picture for the logged-in user.
  Future<void> uploadPhoto(List<int> bytes, String filename) async {
    final u = user;
    if (u == null) return;
    final json = await api.upload('/users/${u.userId}/photo', bytes, filename) as Map<String, dynamic>;
    await _store(api.token!, json);
  }

  Future<void> removePhoto() async {
    final u = user;
    if (u == null) return;
    final json = await api.delete('/users/${u.userId}/photo') as Map<String, dynamic>;
    await _store(api.token!, json);
  }

  Future<void> logout() async {
    await _clear();
    notifyListeners();
  }

  Future<void> _store(String token, Map<String, dynamic> userJson) async {
    api.token = token;
    user = UserModel.fromJson(userJson);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, token);
    await prefs.setString(_kUser, jsonEncode(userJson));
    notifyListeners();
  }

  Future<void> _clear() async {
    AuthImage.clearCache(); // the next user must not see this user's pictures
    api.token = null;
    user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kUser);
  }
}
