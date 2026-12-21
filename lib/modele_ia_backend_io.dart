import 'dart:typed_data';

import 'package:tflite_flutter/tflite_flutter.dart';

import 'modele_ia_backend_base.dart';

/// Implémentation native (Android / iOS / desktop) utilisant `tflite_flutter`.
class _BackendTfliteIO implements ModeleIABackend {
  Interpreter? _interpreter;

  @override
  bool get estDisponible => true;

  @override
  Future<void> charger(String cheminModele) async {
    _interpreter?.close();
    final interpreter = await Interpreter.fromAsset(cheminModele);
    _interpreter = interpreter;
  }

  @override
  List<double> executer(
    Float32List tenseurEntree,
    int tailleEntree,
    int nombreClasses,
  ) {
    final interpreter = _interpreter;
    if (interpreter == null) {
      throw StateError('Le modèle TFLite doit être chargé avant l’inférence.');
    }

    final shapeSortie = interpreter.getOutputTensor(0).shape;
    final nbSorties = shapeSortie.isNotEmpty ? shapeSortie.last : nombreClasses;

    final sortie = List.generate(1, (_) => List<double>.filled(nbSorties, 0.0));

    // Passage direct du ByteBuffer pour éviter d'allouer 150k listes Dart.
    interpreter.run(tenseurEntree.buffer, sortie);
    return sortie.first;
  }

  @override
  void liberer() {
    _interpreter?.close();
    _interpreter = null;
  }
}

ModeleIABackend creerBackendPlateforme() => _BackendTfliteIO();
