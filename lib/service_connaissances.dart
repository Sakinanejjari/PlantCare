import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'fiche_maladie.dart';

/// Charge les fiches depuis assets/connaissances/maladies.json
/// et retrouve la fiche correspondant à la classe prédite par le modèle.
class ServiceConnaissances {
  ServiceConnaissances._();
  static final ServiceConnaissances instance = ServiceConnaissances._();

  static const String _chemin = 'assets/connaissances/maladies.json';

  List<FicheMaladie>? _fiches;

  Future<List<FicheMaladie>> toutesLesFiches() async {
    if (_fiches != null) return _fiches!;
    final texte = await rootBundle.loadString(_chemin);
    final donnees = jsonDecode(texte) as Map<String, dynamic>;
    _fiches = (donnees['fiches'] as List<dynamic>)
        .map((e) => FicheMaladie.fromJson(e as Map<String, dynamic>))
        .toList();
    return _fiches!;
  }

  /// Retourne la fiche associée à [classe] (nom de classe du modèle ou id),
  /// ou null si aucune fiche n'existe.
  Future<FicheMaladie?> trouverParClasse(String classe) async {
    final cle = _normaliser(classe);
    for (final fiche in await toutesLesFiches()) {
      if (_normaliser(fiche.classeModele) == cle ||
          _normaliser(fiche.id) == cle) {
        return fiche;
      }
    }
    return null;
  }

  static String _normaliser(String s) =>
      s.trim().toLowerCase().replaceAll(RegExp(r'[\s\-_]+'), '_');
}
