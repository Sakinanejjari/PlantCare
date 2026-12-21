import 'dart:typed_data';

import 'modele_ia_backend_base.dart';

/// Implémentation de secours pour les plateformes Web (Chrome, Edge, etc.)
/// où `tflite_flutter` (dart:ffi) n'est pas disponible.
class _BackendWebStub implements ModeleIABackend {
  @override
  bool get estDisponible => false;

  @override
  Future<void> charger(String cheminModele) async {
    throw UnsupportedError(
      'TensorFlow Lite (tflite_flutter) nécessite Android/iOS et ne peut pas '
      's’exécuter directement dans le navigateur web.',
    );
  }

  @override
  List<double> executer(
    Float32List tenseurEntree,
    int tailleEntree,
    int nombreClasses,
  ) {
    throw UnsupportedError(
      'Inférence TensorFlow Lite non disponible sur le Web.',
    );
  }

  @override
  void liberer() {}
}

ModeleIABackend creerBackendPlateforme() => _BackendWebStub();
