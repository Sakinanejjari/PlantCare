import 'package:flutter/material.dart';

import 'fiche_maladie.dart';
import 'service_connaissances.dart';

class ConseilsPage extends StatefulWidget {
  const ConseilsPage({super.key});

  @override
  State<ConseilsPage> createState() => _ConseilsPageState();
}

class _ConseilsPageState extends State<ConseilsPage> {
  // Couleurs de la page
  static const vert = Color(0xFF237600);
  static const vertFonce = Color(0xFF07351C);
  static const fond = Color(0xFFF5F8F2);
  static const vertClair = Color(0xFFE5F2D9);

  // Images et style visuel des plantes
  static const _images = {
    'Tomate': 'assets/tomate.png',
    'Pomme de terre': 'assets/poTerre.png',
  };

  static const _iconesPlantes = <String, IconData>{
    'Tomate': Icons.eco,
    'Pomme de terre': Icons.grass,
    'Pommier': Icons.park_outlined,
    'Cerisier': Icons.local_florist_outlined,
    'Maïs': Icons.grain,
    'Vigne': Icons.spa_outlined,
    'Agrumes': Icons.wb_sunny_outlined,
    'Pêcher': Icons.nature_outlined,
    'Poivron': Icons.energy_savings_leaf_outlined,
    'Courge': Icons.yard_outlined,
    'Fraise': Icons.favorite_outline,
  };

  static const _couleursPlantes = <String, List<Color>>{
    'Pommier': [Color(0xFFDCFCE7), Color(0xFF86EFAC)],
    'Cerisier': [Color(0xFFFCE7F3), Color(0xFFF9A8D4)],
    'Maïs': [Color(0xFFFEF9C3), Color(0xFFFDE047)],
    'Vigne': [Color(0xFFF3E8FF), Color(0xFFD8B4FE)],
    'Agrumes': [Color(0xFFFFEDD5), Color(0xFFFDBA74)],
    'Pêcher': [Color(0xFFFFE4E6), Color(0xFFFDA4AF)],
    'Poivron': [Color(0xFFECFCCB), Color(0xFFBEF264)],
    'Courge': [Color(0xFFFEF3C7), Color(0xFFFCD34D)],
    'Fraise': [Color(0xFFFEE2E2), Color(0xFFFCA5A5)],
  };

  final _recherche = TextEditingController();

  // Fiches chargées depuis la base de connaissances (maladies uniquement)
  List<FicheMaladie> _maladies = [];
  bool _chargement = true;
  String? _erreur;

  String? _plante;
  FicheMaladie? _selection;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  // Charger les fiches depuis assets/connaissances/maladies.json
  Future<void> _charger() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final fiches = await ServiceConnaissances.instance.toutesLesFiches();
      if (!mounted) return;

      setState(() {
        _maladies = fiches.where((f) => !f.saine).toList();
        _chargement = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _erreur = 'Impossible de charger les conseils.';
        _chargement = false;
      });
    }
  }

  // Sélectionner une plante
  void _choisirPlante(String? nom) {
    _recherche.clear();

    setState(() {
      _plante = nom;
      _selection = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final fiche = _selection;

    return Scaffold(
      backgroundColor: fond,

      appBar: AppBar(
        backgroundColor: fond,
        surfaceTintColor: Colors.transparent,
        foregroundColor: vertFonce,
        elevation: 0,
        centerTitle: true,
        title: _logo(),
      ),

      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _banniere(),

                const SizedBox(height: 18),

                _barreRecherche(),

                const SizedBox(height: 20),

                // Afficher la plante sélectionnée
                if (_plante != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InputChip(
                      label: Text(_plante!),
                      backgroundColor: vertClair,
                      side: BorderSide.none,
                      onDeleted: () => _choisirPlante(null),
                    ),
                  ),

                // Chargement, erreur, résultats ou fiche
                if (_chargement)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: CircularProgressIndicator(color: vert),
                    ),
                  )
                else if (_erreur != null)
                  _messageErreur()
                else if (fiche == null)
                  _resultats()
                else
                  _ficheConseils(fiche),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Message d'erreur avec bouton pour réessayer
  Widget _messageErreur() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: [
          Text(
            _erreur!,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: _charger,
            icon: const Icon(Icons.refresh, color: vert),
            label: const Text(
              'Réessayer',
              style: TextStyle(color: vert),
            ),
          ),
        ],
      ),
    );
  }

  // Recherche des plantes et des maladies
  Widget _resultats() {
    final mot = _recherche.text.trim().toLowerCase();

    // Plantes présentes dans la base de connaissances
    final plantes = _maladies
        .map((m) => m.plante)
        .toSet()
        .where((nom) => nom.toLowerCase().contains(mot))
        .toList();

    final maladies = _maladies.where((m) {
      if (_plante != null && m.plante != _plante) {
        return false;
      }

      return '${m.nomMaladie} ${m.plante}'.toLowerCase().contains(mot);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Affichage des plantes
        if (_plante == null && plantes.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _titre('Explorez vos plantes'),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: vertClair,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${plantes.length} plantes • ${_maladies.length} fiches',
                  style: const TextStyle(
                    color: vertFonce,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          LayoutBuilder(
            builder: (context, constraints) {
              final colonnes = constraints.maxWidth >= 600 ? 3 : 2;
              const espace = 12.0;
              final largeurCarte =
                  (constraints.maxWidth - espace * (colonnes - 1)) / colonnes;

              return Wrap(
                spacing: espace,
                runSpacing: espace,
                children: [
                  for (final nom in plantes)
                    SizedBox(
                      width: largeurCarte,
                      child: _cartePlante(
                        nom,
                        _images[nom],
                        _maladies.where((m) => m.plante == nom).length,
                      ),
                    ),
                ],
              );
            },
          ),
        ],

        // Affichage des maladies
        if (_plante != null || mot.isNotEmpty) ...[
          const SizedBox(height: 16),

          _titre(
            _plante == null
                ? 'Résultats de recherche'
                : 'Maladies — $_plante',
          ),

          const SizedBox(height: 12),

          if (maladies.isEmpty)
            const Center(
              child: Text(
                'Aucun résultat trouvé.',
                style: TextStyle(color: Colors.grey),
              ),
            ),

          for (final m in maladies) _carteMaladie(m),
        ],
      ],
    );
  }

  // Logo de l'application
  Widget _logo() {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: 'Plant',
            style: TextStyle(color: vertFonce),
            children: [
              TextSpan(
                text: 'Care',
                style: TextStyle(
                  color: Color(0xFF78B900),
                ),
              ),
            ],
          ),
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),

        SizedBox(width: 5),

        Icon(
          Icons.eco_outlined,
          color: vert,
          size: 28,
        ),
      ],
    );
  }

  // Bannière de présentation
  Widget _banniere() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF357C4C),
            Color(0xFF1D6E3B),
            Color(0xFF1D6C3B),
          ],
          stops: [0, 0.35, 1],
        ),
      ),

      child: const ListTile(
        leading: Icon(
          Icons.menu_book_rounded,
          color: Color(0xFFD0EDAA),
          size: 32,
        ),

        title: Text(
          'Conseils généraux',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          'Protégez vos plantes au quotidien.',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  // Barre de recherche
  Widget _barreRecherche() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),

      child: TextField(
        controller: _recherche,

        onChanged: (valeur) {
          setState(() {
            _selection = null;
          });
        },

        decoration: InputDecoration(
          hintText: _plante == null
              ? 'Rechercher une plante ou une maladie...'
              : 'Rechercher une maladie...',

          hintStyle: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
          ),

          prefixIcon: const Icon(
            Icons.search,
            color: vert,
            size: 27,
          ),

          suffixIcon: _recherche.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => _choisirPlante(_plante),
                )
              : null,

          border: InputBorder.none,

          contentPadding: const EdgeInsets.symmetric(
            vertical: 17,
          ),
        ),
      ),
    );
  }

  // Style commun des titres
  Widget _titre(String nom) {
    return Text(
      nom,
      style: const TextStyle(
        color: vertFonce,
        fontSize: 19,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // Carte d'une plante
  Widget _cartePlante(String nom, String? image, int nbMaladies) {
    final couleurs = _couleursPlantes[nom] ??
        const [Color(0xFFE5F2D9), Color(0xFFC8E6B0)];
    final icone = _iconesPlantes[nom] ?? Icons.eco_outlined;

    final imageParDefaut = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: couleurs,
        ),
      ),
      child: Center(
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icone,
            color: vertFonce,
            size: 32,
          ),
        ),
      ),
    );

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE4EBDD)),
      ),

      child: InkWell(
        onTap: () => _choisirPlante(nom),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.55,
              child: image == null
                  ? imageParDefaut
                  : Image.asset(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return imageParDefaut;
                      },
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(13),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nom,
                          style: const TextStyle(
                            color: vertFonce,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          nbMaladies > 1
                              ? '$nbMaladies maladies'
                              : '$nbMaladies maladie',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: vertClair,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: vert,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Carte d'une maladie
  Widget _carteMaladie(FicheMaladie m) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),

      child: ListTile(
        onTap: () {
          setState(() {
            _selection = m;
          });

          FocusScope.of(context).unfocus();
        },

        leading: const CircleAvatar(
          backgroundColor: vertClair,
          child: Icon(
            Icons.eco_outlined,
            color: vert,
          ),
        ),

        title: Text(
          m.nomMaladie,
          style: const TextStyle(
            color: vertFonce,
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(m.plante),

        trailing: const Icon(
          Icons.chevron_right,
          color: vert,
        ),
      ),
    );
  }

  // Fiche complète d'une maladie
  Widget _ficheConseils(FicheMaladie m) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () {
            setState(() {
              _selection = null;
            });
          },

          icon: const Icon(
            Icons.arrow_back,
            color: vert,
          ),

          label: const Text(
            'Retour aux résultats',
            style: TextStyle(color: vert),
          ),
        ),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                m.nomMaladie,
                style: const TextStyle(
                  color: vertFonce,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                m.plante,
                style: const TextStyle(
                  color: vert,
                  fontSize: 16,
                ),
              ),

              if (m.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  m.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],

              const Divider(height: 30),

              _liste(
                Icons.search,
                'Symptômes',
                m.symptomes,
              ),

              _liste(
                Icons.help_outline,
                'Causes possibles',
                m.causes,
              ),

              _liste(
                Icons.medical_services_outlined,
                'Traitement',
                m.traitement,
              ),

              _information(
                Icons.water_drop_outlined,
                'Arrosage',
                m.arrosage,
              ),

              _information(
                Icons.eco_outlined,
                'Entretien',
                m.entretien,
              ),

              _information(
                Icons.visibility_outlined,
                'Surveillance',
                m.surveillance,
              ),

              _information(
                Icons.cleaning_services_outlined,
                'Hygiène',
                m.hygiene,
              ),

              _information(
                Icons.shield_outlined,
                'Prévention',
                m.prevention,
              ),

              const Divider(height: 25),

              if (m.source.isNotEmpty)
                Text(
                  'Source : ${m.source}',
                  style: const TextStyle(
                    color: vert,
                    fontSize: 12,
                  ),
                ),

              const SizedBox(height: 10),

              const Text(
                'Ces conseils ne remplacent pas l’avis '
                'd’un spécialiste agricole.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Rubrique contenant une liste d'éléments (symptômes, causes, traitement)
  Widget _liste(
    IconData icone,
    String titre,
    List<String> elements,
  ) {
    return _information(
      icone,
      titre,
      elements.map((e) => '• $e').join('\n'),
    );
  }

  // Style commun des rubriques de conseils
  Widget _information(
    IconData icone,
    String titre,
    String contenu,
  ) {
    // Ne rien afficher si la rubrique est vide
    if (contenu.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return ListTile(
      contentPadding: EdgeInsets.zero,

      leading: Icon(icone, color: vert),

      title: Text(
        titre,
        style: const TextStyle(
          color: vertFonce,
          fontWeight: FontWeight.bold,
        ),
      ),

      subtitle: Text(
        contenu,
        style: const TextStyle(
          fontSize: 14,
          height: 1.5,
        ),
      ),
    );
  }
}
