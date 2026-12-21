import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

import 'modele_ia_backend_base.dart';
import 'modele_ia_backend_stub.dart'
    if (dart.library.io) 'modele_ia_backend_io.dart';
import 'resultat_analyse.dart';

/// Type de normalisation des pixels attendue par le modèle entraîné.
enum NormalisationImage {
  /// Pixels dans [0.0, 1.0] : `pixel / 255.0`.
  zeroAUn,

  /// Pixels dans [-1.0, 1.0] : `(pixel / 127.5) - 1.0` (standard MobileNetV2).
  moinsUnAUn,

  /// Pixels bruts dans [0.0, 255.0] : `pixel.toDouble()`.
  brut255,
}

/// Erreur fonctionnelle claire levée par le module IA.
class ModeleIAException implements Exception {
  final String message;

  /// Vrai si le problème vient de la plateforme (ex. Chrome/Web sans TFLite).
  final bool plateformeNonSupportee;

  /// Vrai si le fichier `.tflite` n'est pas encore présent dans les assets.
  final bool modeleAbsent;

  const ModeleIAException(
    this.message, {
    this.plateformeNonSupportee = false,
    this.modeleAbsent = false,
  });

  @override
  String toString() => message;
}

/// Service d'inférence IA (conforme à la classe `ModeleIA` du diagramme UML).
class ModeleIA {
  ModeleIA({
    this.cheminModele = 'assets/modele/plantcare_model.tflite',
    this.cheminLabels = 'assets/modele/labels.txt',
    this.tailleEntree = 224,
    this.seuilConfiance = 0.70,
    // plantcare_model.tflite intègre déjà le prétraitement MobileNetV2 dans
    // son graphe : il attend des pixels RGB bruts float32 dans [0, 255].
    this.normalisation = NormalisationImage.brut255,
    this.urlApiWeb = 'http://127.0.0.1:8000/predict',
  }) : _backend = creerBackendPlateforme();

  static final ModeleIA instance = ModeleIA();

  final String cheminModele;
  final String cheminLabels;
  final int tailleEntree;
  final double seuilConfiance;
  final NormalisationImage normalisation;

  /// Endpoint FastAPI local (ONNX Runtime) utilisé sur le Web (Chrome), où
  /// `tflite_flutter` (dart:ffi) n'est pas disponible.
  final String urlApiWeb;

  final ModeleIABackend _backend;

  List<String> _labels = const [];
  bool _estCharge = false;

  /// Vrai si le modèle TFLite et ses labels sont prêts pour l'inférence.
  bool get estCharge => _estCharge;

  /// Vrai sur Android/iOS/desktop ; faux sur le Web (Chrome/Edge).
  bool get estPlateformeNative => _backend.estDisponible;

  /// Labels chargés depuis [cheminLabels].
  List<String> get labels => List.unmodifiable(_labels);

  /// Charge les labels et le modèle TensorFlow Lite (étapes avant `predire`).
  Future<void> charger() async {
    if (_estCharge) return;

    // 1. Charger les labels (fonctionne sur toutes les plateformes).
    try {
      final contenu = await rootBundle.loadString(cheminLabels);
      _labels = contenu
          .split(RegExp(r'\r?\n'))
          .map((ligne) => ligne.trim())
          .where((ligne) => ligne.isNotEmpty)
          .toList();
    } catch (_) {
      throw ModeleIAException(
        'Impossible de charger la liste des classes ($cheminLabels).',
      );
    }

    if (_labels.isEmpty) {
      throw const ModeleIAException(
        'Le fichier labels.txt est vide.',
      );
    }

    // 2. Vérifier que la plateforme supporte TFLite.
    if (!_backend.estDisponible) {
      throw const ModeleIAException(
        'Le runtime TensorFlow Lite (tflite_flutter) ne fonctionne pas dans '
        'un navigateur web. Lancez l’application sur Android pour exécuter '
        'le modèle réel, ou utilisez le mode démonstration ci-dessous pour '
        'tester le parcours complet.',
        plateformeNonSupportee: true,
      );
    }

    // 3. Charger le modèle `.tflite`.
    try {
      await _backend.charger(cheminModele);
      _estCharge = true;
    } catch (e) {
      final texte = e.toString().toLowerCase();
      final absent = texte.contains('unable to load asset') ||
          texte.contains('not found') ||
          texte.contains('no such file');
      throw ModeleIAException(
        absent
            ? 'Fichier modèle introuvable ($cheminModele). '
                'Ajoutez le modèle entraîné puis déclarez-le dans pubspec.yaml.'
            : 'Erreur lors du chargement du modèle IA : $e',
        modeleAbsent: absent,
      );
    }
  }

  /// Prétraite l'image en tenseur `[1, tailleEntree, tailleEntree, 3]` (RGB).
  /// Correspond à `Image.pretraiter(): Tenseur` dans le diagramme UML.
  static Float32List pretraiterEnTenseur(
    Uint8List imageBytes, {
    int tailleEntree = 224,
    NormalisationImage normalisation = NormalisationImage.moinsUnAUn,
  }) {
    final decodee = img.decodeImage(imageBytes);
    if (decodee == null) {
      throw const FormatException('Image illisible ou format non accepté.');
    }

    final orientee = img.bakeOrientation(decodee);
    final carree = img.copyResizeCropSquare(orientee, size: tailleEntree);

    final tenseur = Float32List(tailleEntree * tailleEntree * 3);
    var idx = 0;

    for (var y = 0; y < tailleEntree; y++) {
      for (var x = 0; x < tailleEntree; x++) {
        final pixel = carree.getPixel(x, y);
        tenseur[idx++] = _normaliserCanal(pixel.r.toDouble(), normalisation);
        tenseur[idx++] = _normaliserCanal(pixel.g.toDouble(), normalisation);
        tenseur[idx++] = _normaliserCanal(pixel.b.toDouble(), normalisation);
      }
    }

    return tenseur;
  }

  static double _normaliserCanal(double valeur, NormalisationImage mode) {
    return switch (mode) {
      NormalisationImage.zeroAUn => valeur / 255.0,
      NormalisationImage.moinsUnAUn => (valeur / 127.5) - 1.0,
      NormalisationImage.brut255 => valeur,
    };
  }

  /// Exécute le modèle IA sur les octets d'une image et produit un
  /// [ResultatAnalyse] (étapes 17 à 21 du diagramme de séquence).
  ///
  /// - Sur **Android / iOS** : utilise le runtime natif `tflite_flutter`.
  /// - Sur **Web (Chrome)** : appelle l'API locale FastAPI/ONNX (`urlApiWeb`).
  Future<ResultatAnalyse> predire(Uint8List imageBytes) async {
    if (!_backend.estDisponible) {
      return _predireViaApiWeb(imageBytes);
    }

    if (!_estCharge) {
      await charger();
    }

    final tenseur = await compute(
      _pretraiterIsolate,
      _ParametresPretraitement(imageBytes, tailleEntree, normalisation),
    );

    final scoresBruts = _backend.executer(tenseur, tailleEntree, _labels.length);
    if (scoresBruts.isEmpty) {
      throw const ModeleIAException(
        'Le modèle IA n’a retourné aucun score de prédiction.',
      );
    }

    final probabilites = _assurerProbabilites(scoresBruts);
    final nbClasses = math.min(probabilites.length, _labels.length);
    if (nbClasses == 0) {
      throw const ModeleIAException(
        'Incohérence entre les sorties du modèle et labels.txt.',
      );
    }

    var meilleurIndex = 0;
    var meilleurScore = probabilites[0];
    final distribution = <String, double>{};

    for (var i = 0; i < nbClasses; i++) {
      final score = probabilites[i];
      distribution[_labels[i]] = score;
      if (score > meilleurScore) {
        meilleurScore = score;
        meilleurIndex = i;
      }
    }

    final scoresTries = Map.fromEntries(
      distribution.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value)),
    );

    return ResultatAnalyse(
      classePredite: _labels[meilleurIndex],
      scoreConfiance: meilleurScore,
      incertain: meilleurScore < seuilConfiance,
      dateAnalyse: DateTime.now(),
      scoresParClasse: scoresTries,
      sourceModele: 'TensorFlow Lite (local Android)',
    );
  }

  Future<ResultatAnalyse> _predireViaApiWeb(Uint8List imageBytes) async {
    final http.Response reponse;
    try {
      reponse = await http
          .post(
            Uri.parse(urlApiWeb),
            headers: const {'Content-Type': 'application/octet-stream'},
            body: imageBytes,
          )
          .timeout(const Duration(seconds: 20));
    } catch (e) {
      throw ModeleIAException(
        'Serveur IA local inaccessible ($urlApiWeb). Lancez `ml/serveur_ia.py` '
        'pour exécuter le vrai modèle MobileNetV2 ONNX depuis Chrome '
        '(détail : $e).',
        plateformeNonSupportee: true,
      );
    }

    if (reponse.statusCode == 400) {
      String detail = 'Image illisible ou format non accepté.';
      try {
        final json = jsonDecode(utf8.decode(reponse.bodyBytes))
            as Map<String, dynamic>;
        detail = json['detail'] as String? ?? detail;
      } catch (_) {}
      throw FormatException(detail);
    }

    if (reponse.statusCode != 200) {
      throw ModeleIAException(
        'Le serveur IA a retourné une erreur (${reponse.statusCode}).',
      );
    }

    final donnees =
        jsonDecode(utf8.decode(reponse.bodyBytes)) as Map<String, dynamic>;
    final classe = donnees['classe_predite'] as String;
    final score = (donnees['score_confiance'] as num).toDouble();
    final bruts = (donnees['scores_par_classe'] as Map<String, dynamic>?) ?? {};
    final scores = bruts.map(
      (k, v) => MapEntry(k, (v as num).toDouble()),
    );
    final modele = donnees['modele'] as String?;

    return ResultatAnalyse(
      classePredite: classe,
      scoreConfiance: score,
      incertain: score < seuilConfiance,
      dateAnalyse: DateTime.now(),
      scoresParClasse: scores,
      sourceModele: modele ?? 'ONNX Runtime (local)',
    );
  }

  /// Génère un résultat **explicitement marqué comme simulation** pour tester
  /// les écrans de diagnostic/conseils dans Chrome avant l'ajout du `.tflite`.
  ResultatAnalyse simulerPourTestUI({
    required String classeModele,
    required double scoreConfiance,
  }) {
    final score = scoreConfiance.clamp(0.0, 1.0);
    return ResultatAnalyse(
      classePredite: classeModele,
      scoreConfiance: score,
      incertain: score < seuilConfiance,
      dateAnalyse: DateTime.now(),
      estSimulation: true,
      scoresParClasse: {classeModele: score},
    );
  }

  /// Applique softmax uniquement si les sorties ne sont pas déjà des
  /// probabilités comprises dans [0, 1] dont la somme vaut ~1.
  List<double> _assurerProbabilites(List<double> bruts) {
    final somme = bruts.fold<double>(0.0, (acc, v) => acc + v);
    final toutesBornees = bruts.every((v) => v >= 0.0 && v <= 1.0);
    if (toutesBornees && (somme - 1.0).abs() < 0.05) {
      return bruts;
    }

    final maxVal = bruts.reduce(math.max);
    final exps = bruts.map((v) => math.exp(v - maxVal)).toList();
    final sommeExps = exps.fold<double>(0.0, (acc, v) => acc + v);
    if (sommeExps == 0.0) return bruts;
    return exps.map((v) => v / sommeExps).toList();
  }

  /// Libère l'interpréteur TFLite.
  void liberer() {
    _backend.liberer();
    _estCharge = false;
  }
}

class _ParametresPretraitement {
  final Uint8List bytes;
  final int tailleEntree;
  final NormalisationImage normalisation;

  const _ParametresPretraitement(
    this.bytes,
    this.tailleEntree,
    this.normalisation,
  );
}

Float32List _pretraiterIsolate(_ParametresPretraitement p) {
  return ModeleIA.pretraiterEnTenseur(
    p.bytes,
    tailleEntree: p.tailleEntree,
    normalisation: p.normalisation,
  );
}
