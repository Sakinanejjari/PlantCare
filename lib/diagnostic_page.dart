import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'fiche_maladie.dart';
import 'modele_ia.dart';
import 'resultat_analyse.dart';
import 'service_connaissances.dart';

/// Page dédiée à l'exécution de l'IA et à l'affichage du diagnostic
/// (étapes 17 à 27 du diagramme de séquence UML).
class DiagnosticPage extends StatefulWidget {
  const DiagnosticPage({
    super.key,
    required this.imageBytes,
    this.imageFloue = false,
    this.modele,
  });

  final Uint8List imageBytes;
  final bool imageFloue;
  final ModeleIA? modele;

  @override
  State<DiagnosticPage> createState() => _DiagnosticPageState();
}

class _DiagnosticPageState extends State<DiagnosticPage> {
  static const _vert = Color(0xFF237600);
  static const _vertFonce = Color(0xFF07351C);
  static const _fond = Color(0xFFF5F8F2);
  static const _vertClair = Color(0xFFE5F2D9);
  static const _orange = Color(0xFFB45309);
  static const _orangeClair = Color(0xFFFEF3C7);
  static const _rouge = Color(0xFFB91C1C);
  static const _rougeClair = Color(0xFFFEE2E2);

  late final ModeleIA _modele = widget.modele ?? ModeleIA.instance;

  bool _chargement = true;
  ResultatAnalyse? _resultat;
  FicheMaladie? _fiche;
  Map<String, String> _nomsLisibles = const {};
  String? _erreur;
  bool _modeDemoDisponible = false;

  @override
  void initState() {
    super.initState();
    _lancerAnalyse();
  }

  Future<void> _lancerAnalyse() async {
    setState(() {
      _chargement = true;
      _resultat = null;
      _fiche = null;
      _erreur = null;
      _modeDemoDisponible = false;
    });

    try {
      // Étapes 17 à 21 : prétraitement en tenseur + inférence + ResultatAnalyse
      final resultat = await _modele.predire(widget.imageBytes);
      await _chargerFicheSiNecessaire(resultat);
    } on FormatException catch (e) {
      // Étape 27 : image illisible ou format non accepté
      if (!mounted) return;
      setState(() {
        _erreur = e.message;
        _chargement = false;
      });
    } on ModeleIAException catch (e) {
      if (!mounted) return;
      setState(() {
        _erreur = e.message;
        _modeDemoDisponible = e.plateformeNonSupportee || e.modeleAbsent;
        _chargement = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erreur = 'Erreur pendant l’analyse IA : $e';
        _chargement = false;
      });
    }
  }

  Future<void> _chargerFicheSiNecessaire(ResultatAnalyse resultat) async {
    FicheMaladie? fiche;
    final noms = <String, String>{};
    try {
      for (final f in await ServiceConnaissances.instance.toutesLesFiches()) {
        noms[f.classeModele] =
            f.plante.isNotEmpty ? '${f.nomMaladie} (${f.plante})' : f.nomMaladie;
      }
      // Étapes 22 à 26 : si confiance suffisante, rechercher la fiche associée
      if (!resultat.estIncertain()) {
        fiche = await ServiceConnaissances.instance
            .trouverParClasse(resultat.classePredite);
      }
    } catch (_) {
      fiche = null;
    }

    if (!mounted) return;
    setState(() {
      _resultat = resultat;
      _fiche = fiche;
      _nomsLisibles = noms;
      _chargement = false;
    });
  }

  String _formaterIdentifiant(String classeModele) {
    return classeModele
        .replaceAll('___', ' — ')
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _libelleClasse(String classeModele) {
    return _nomsLisibles[classeModele] ?? _formaterIdentifiant(classeModele);
  }

  Future<void> _testerSimulation(String classe, double confiance) async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final simule = _modele.simulerPourTestUI(
      classeModele: classe,
      scoreConfiance: confiance,
    );
    await _chargerFicheSiNecessaire(simule);
  }

  void _testerErreur() {
    setState(() {
      _chargement = false;
      _resultat = null;
      _fiche = null;
      _modeDemoDisponible = true;
      _erreur =
          'Erreur simulée pendant l’inférence : impossible d’exécuter le modèle.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fond,
      appBar: AppBar(
        backgroundColor: _fond,
        surfaceTintColor: Colors.transparent,
        foregroundColor: _vertFonce,
        elevation: 0,
        title: const Text(
          'Diagnostic IA',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _apercoImage(),
                if (widget.imageFloue) ...[
                  const SizedBox(height: 12),
                  _bandeauInfo(
                    icone: Icons.blur_on,
                    couleur: _orange,
                    fond: _orangeClair,
                    titre: 'Image potentiellement floue',
                    texte:
                        'La photo semble peu nette. En cas de doute, reprenez '
                        'une photo bien éclairée et proche de la feuille.',
                  ),
                ],
                const SizedBox(height: 18),
                if (_chargement)
                  _vueChargement()
                else if (_erreur != null)
                  _vueErreur()
                else if (_resultat != null)
                  _vueResultat(_resultat!),
                const SizedBox(height: 22),
                _actionsNavigation(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _apercoImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        color: Colors.white,
        constraints: const BoxConstraints(maxHeight: 280),
        width: double.infinity,
        child: Image.memory(
          widget.imageBytes,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const SizedBox(
            height: 160,
            child: Center(
              child: Icon(Icons.broken_image_outlined, size: 48, color: Colors.grey),
            ),
          ),
        ),
      ),
    );
  }

  Widget _vueChargement() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          CircularProgressIndicator(color: _vert),
          SizedBox(height: 16),
          Text(
            'Analyse de la feuille en cours...',
            style: TextStyle(
              color: _vertFonce,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Prétraitement de l’image et exécution du modèle IA.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _vueErreur() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _bandeauInfo(
          icone: Icons.error_outline,
          couleur: _rouge,
          fond: _rougeClair,
          titre: _modeDemoDisponible
              ? 'Modèle TFLite non exécuté'
              : 'Analyse impossible',
          texte: _erreur!,
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: _vert),
            onPressed: _lancerAnalyse,
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
          ),
        ),
        if (_modeDemoDisponible) ...[
          const SizedBox(height: 20),
          _panneauDemoUI(),
        ],
      ],
    );
  }

  Widget _panneauDemoUI() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD5E4C8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.science_outlined, color: _vert),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tester le parcours UI (simulation explicite)',
                  style: TextStyle(
                    color: _vertFonce,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Ces boutons permettent de valider les 4 cas du diagramme de '
            'séquence en attendant le modèle .tflite sur Android.',
            style: TextStyle(color: Colors.black54, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () =>
                    _testerSimulation('Tomato___Late_blight', 0.89),
                icon: const Icon(Icons.check_circle_outline, color: _vert),
                label: const Text('Fiche trouvée (89 %)'),
              ),
              OutlinedButton.icon(
                onPressed: () => _testerSimulation('Tomato___healthy', 0.94),
                icon: const Icon(Icons.eco_outlined, color: _vert),
                label: const Text('Feuille saine (94 %)'),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    _testerSimulation('Potato___Early_blight', 0.48),
                icon: const Icon(Icons.help_outline, color: _orange),
                label: const Text('Résultat incertain (48 %)'),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    _testerSimulation('Pepper___Bacterial_spot', 0.85),
                icon: const Icon(Icons.info_outline, color: Colors.blueGrey),
                label: const Text('Aucune fiche (85 %)'),
              ),
              OutlinedButton.icon(
                onPressed: _testerErreur,
                icon: const Icon(Icons.error_outline, color: _rouge),
                label: const Text('Erreur inférence'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _vueResultat(ResultatAnalyse r) {
    final fiche = _fiche;
    final incertain = r.estIncertain();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (r.estSimulation) ...[
          _bandeauInfo(
            icone: Icons.science_outlined,
            couleur: _orange,
            fond: _orangeClair,
            titre: 'MODE SIMULATION — Pas un vrai diagnostic IA',
            texte:
                'Ce résultat est simulé pour tester l’interface et la base de '
                'connaissances. Lancez sur Android avec plantcare_model.tflite '
                'pour une prédiction réelle.',
          ),
          const SizedBox(height: 12),
        ],
        _carteResumePrediction(r, fiche),
        const SizedBox(height: 14),
        if (incertain)
          _bandeauInfo(
            icone: Icons.warning_amber_rounded,
            couleur: _orange,
            fond: _orangeClair,
            titre: 'Résultat incertain',
            texte:
                'Le score de confiance (${r.confiancePourcentage.toStringAsFixed(1)} %) '
                'est inférieur au seuil retenu '
                '(${(_modele.seuilConfiance * 100).toStringAsFixed(0)} %). '
                'Reprenez une photo nette d’une seule feuille bien éclairée ou '
                'consultez un spécialiste agricole.',
          )
        else if (fiche == null)
          _bandeauInfo(
            icone: Icons.info_outline,
            couleur: Colors.blueGrey,
            fond: const Color(0xFFE2E8F0),
            titre: 'Aucune fiche associée',
            texte:
                'La classe « ${r.classePredite} » a été prédite, mais aucune '
                'fiche correspondante n’est disponible dans la base de '
                'connaissances.',
          )
        else
          _carteFicheMaladie(fiche),
        const SizedBox(height: 14),
        const Text(
          'Aide à l’identification : les résultats fournis par le modèle sont '
          'des prédictions et ne remplacent pas l’avis d’un spécialiste '
          'agricole.',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 12,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _carteResumePrediction(ResultatAnalyse r, FicheMaladie? fiche) {
    final incertain = r.estIncertain();
    final couleurPrincipale = incertain
        ? _orange
        : (fiche?.saine == true ? _vert : _vertFonce);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: incertain ? _orangeClair : _vertClair,
                child: Icon(
                  incertain
                      ? Icons.help_outline
                      : (fiche?.saine == true
                          ? Icons.verified_outlined
                          : Icons.eco_outlined),
                  color: incertain ? _orange : _vert,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      incertain
                          ? 'Prédiction incertaine'
                          : (fiche?.nomMaladie ?? _libelleClasse(r.classePredite)),
                      style: TextStyle(
                        color: couleurPrincipale,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fiche != null && fiche.plante.isNotEmpty
                          ? '${fiche.plante} • ${_formaterIdentifiant(r.classePredite)}'
                          : _formaterIdentifiant(r.classePredite),
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Score de confiance',
                style: TextStyle(
                  color: _vertFonce,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${r.confiancePourcentage.toStringAsFixed(1)} %',
                style: TextStyle(
                  color: couleurPrincipale,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: r.scoreConfiance.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: _vertClair,
              color: incertain ? _orange : _vert,
            ),
          ),
          if (r.sourceModele != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.memory, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Modèle exécuté : ${r.sourceModele}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
          if (r.scoresParClasse.length > 1) ...[
            const Divider(height: 24),
            const Text(
              'Meilleures prédictions du modèle',
              style: TextStyle(
                color: _vertFonce,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            for (final entry in r.scoresParClasse.entries.take(3)) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _libelleClasse(entry.key),
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(entry.value * 100).toStringAsFixed(1)} %',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _vertFonce,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: entry.value.clamp(0.0, 1.0),
                  minHeight: 5,
                  backgroundColor: _vertClair,
                  color: _vert.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ],
        ],
      ),
    );
  }

  Widget _carteFicheMaladie(FicheMaladie m) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (m.description.isNotEmpty) ...[
            Text(
              m.description,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
            const Divider(height: 28),
          ],
          _liste(Icons.search, 'Symptômes', m.symptomes),
          _liste(Icons.help_outline, 'Causes possibles', m.causes),
          _liste(Icons.medical_services_outlined, 'Traitement', m.traitement),
          _information(Icons.water_drop_outlined, 'Arrosage', m.arrosage),
          _information(Icons.eco_outlined, 'Entretien', m.entretien),
          _information(Icons.visibility_outlined, 'Surveillance', m.surveillance),
          _information(Icons.cleaning_services_outlined, 'Hygiène', m.hygiene),
          _information(Icons.shield_outlined, 'Prévention', m.prevention),
          if (m.source.isNotEmpty) ...[
            const Divider(height: 24),
            Text(
              'Source : ${m.source}',
              style: const TextStyle(color: _vert, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _liste(IconData icone, String titre, List<String> elements) {
    return _information(
      icone,
      titre,
      elements.map((e) => '• $e').join('\n'),
    );
  }

  Widget _information(IconData icone, String titre, String contenu) {
    if (contenu.trim().isEmpty) return const SizedBox.shrink();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icone, color: _vert),
      title: Text(
        titre,
        style: const TextStyle(color: _vertFonce, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        contenu,
        style: const TextStyle(fontSize: 14, height: 1.5),
      ),
    );
  }

  Widget _bandeauInfo({
    required IconData icone,
    required Color couleur,
    required Color fond,
    required String titre,
    required String texte,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: couleur),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: TextStyle(
                    color: couleur,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  texte,
                  style: const TextStyle(fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionsNavigation() {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: _vert),
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.photo_camera_outlined),
          label: const Text('Nouvelle analyse'),
        ),
        OutlinedButton.icon(
          onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          icon: const Icon(Icons.home_outlined, color: _vert),
          label: const Text(
            'Retour à l’accueil',
            style: TextStyle(color: _vert),
          ),
        ),
      ],
    );
  }
}
