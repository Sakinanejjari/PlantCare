/// Résultat produit par le module IA (conforme au diagramme de classes UML).
class ResultatAnalyse {
  final String classePredite;
  final double scoreConfiance;
  final bool incertain;
  final DateTime dateAnalyse;

  /// Indique si ce résultat provient d'une simulation (ex. navigateur web sans
  /// runtime TFLite natif) afin de ne jamais le confondre avec une vraie
  /// prédiction du modèle.
  final bool estSimulation;

  /// Distribution des probabilités par classe (optionnelle, triée pour debug
  /// ou affichage détaillé).
  final Map<String, double> scoresParClasse;

  /// Nom du moteur / modèle ayant produit le résultat (ex. TFLite local ou
  /// serveur local ONNX).
  final String? sourceModele;

  const ResultatAnalyse({
    required this.classePredite,
    required this.scoreConfiance,
    required this.incertain,
    required this.dateAnalyse,
    this.estSimulation = false,
    this.scoresParClasse = const {},
    this.sourceModele,
  });

  /// Retourne vrai lorsque la confiance est insuffisante ou marquée incertaine.
  bool estIncertain() => incertain;

  /// Pourcentage de confiance lisible (0 à 100).
  double get confiancePourcentage => (scoreConfiance.clamp(0.0, 1.0)) * 100;
}
