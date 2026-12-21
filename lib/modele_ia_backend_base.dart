import 'dart:typed_data';

/// Contrat commun pour exécuter un modèle TFLite selon la plateforme.
abstract class ModeleIABackend {
  /// Vrai si le runtime natif TensorFlow Lite est disponible sur la plateforme.
  bool get estDisponible;

  /// Charge l'interpréteur depuis les assets Flutter.
  Future<void> charger(String cheminModele);

  /// Exécute l'inférence sur un tenseur plat [1, tailleEntree, tailleEntree, 3]
  /// et retourne la liste des scores par classe.
  List<double> executer(
    Float32List tenseurEntree,
    int tailleEntree,
    int nombreClasses,
  );

  /// Libère les ressources natives du modèle.
  void liberer();
}
