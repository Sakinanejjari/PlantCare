import 'dart:convert';

import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'plant_data.dart';

final auth = AuthProvider();

class AuthProvider extends ChangeNotifier {
  static const _sessionKey = 'plantcare_user_id';

  final _preferences = SharedPreferencesAsync();
  int? _userId;

  bool get isConnected => _userId != null;

  Future<void> lancement() async {
    final id = await _preferences.getInt(_sessionKey);
    if (id == null) return;

    final db = await PlantData.instance.database;
    final users = await db.query(
      'users',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (users.isEmpty) {
      await _preferences.remove(_sessionKey);
      return;
    }

    _userId = id;
    notifyListeners();
  }

  Future<String?> inscription({
    required String nom,
    required String email,
    required String password,
    required DateTime dateNaissance,
  }) async {
    if (password.length < 6 || utf8.encode(password).length > 72) {
      return 'Le mot de passe doit contenir au moins 6 caractères '
          'et au maximum 72 octets.';
    }

    final db = await PlantData.instance.database;
    final int id;

    try {
      id = await db.insert('users', {
        'nom': nom.trim(),
        'gmail': email.trim().toLowerCase(),
        'password': BCrypt.hashpw(password, BCrypt.gensalt()),
        'date_naissance': dateNaissance.toIso8601String().split('T').first,
      });
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        return 'Cette adresse e-mail est déjà utilisée.';
      }
      rethrow;
    }

    await _connecter(id);
    return null;
  }

  Future<String?> login(String email, String password) async {
    const invalid = 'E-mail ou mot de passe incorrect.';
    if (utf8.encode(password).length > 72) return invalid;

    final db = await PlantData.instance.database;
    final users = await db.query(
      'users',
      columns: ['id', 'password'],
      where: 'gmail = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (users.isEmpty) return invalid;

    final user = users.single;
    if (!BCrypt.checkpw(password, user['password'] as String)) {
      return invalid;
    }

    await _connecter(user['id'] as int);
    return null;
  }

  Future<void> _connecter(int id) async {
    await _preferences.setInt(_sessionKey, id);
    _userId = id;
    notifyListeners();
  }

  Future<void> deconnexion() async {
    await _preferences.remove(_sessionKey);
    _userId = null;
    notifyListeners();
  }
}