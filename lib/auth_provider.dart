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
  String? _nom;
  String? _email;
  String? _dateNaissance;

  bool get isConnected => _userId != null;
  String? get nom => _nom;
  String? get email => _email;
  String? get dateNaissance => _dateNaissance;

  Future<void> lancement() async {
    final id = await _preferences.getInt(_sessionKey);
    if (id == null) return;

    final db = await PlantData.instance.database;
    final users = await db.query(
      'users',
      columns: ['id', 'nom', 'gmail', 'date_naissance'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (users.isEmpty) {
      await _preferences.remove(_sessionKey);
      return;
    }

    final user = users.single;
    _userId = id;
    _nom = user['nom'] as String?;
    _email = user['gmail'] as String?;
    _dateNaissance = user['date_naissance'] as String?;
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

    await _connecter(
      id,
      nom: nom.trim(),
      email: email.trim().toLowerCase(),
      dateNaissance: dateNaissance.toIso8601String().split('T').first,
    );
    return null;
  }

  Future<String?> login(String email, String password) async {
    const invalid = 'E-mail ou mot de passe incorrect.';
    if (utf8.encode(password).length > 72) return invalid;

    final db = await PlantData.instance.database;
    final users = await db.query(
      'users',
      columns: ['id', 'nom', 'gmail', 'password', 'date_naissance'],
      where: 'gmail = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (users.isEmpty) return invalid;

    final user = users.single;
    if (!BCrypt.checkpw(password, user['password'] as String)) {
      return invalid;
    }

    await _connecter(
      user['id'] as int,
      nom: user['nom'] as String?,
      email: user['gmail'] as String?,
      dateNaissance: user['date_naissance'] as String?,
    );
    return null;
  }

  Future<void> _connecter(
    int id, {
    String? nom,
    String? email,
    String? dateNaissance,
  }) async {
    await _preferences.setInt(_sessionKey, id);
    _userId = id;
    _nom = nom;
    _email = email;
    _dateNaissance = dateNaissance;
    notifyListeners();
  }

  Future<void> deconnexion() async {
    await _preferences.remove(_sessionKey);
    _userId = null;
    _nom = null;
    _email = null;
    _dateNaissance = null;
    notifyListeners();
  }
}