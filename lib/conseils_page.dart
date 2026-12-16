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

  // Images des plantes (nom de la plante -> image)
  static const _images = {
    'Tomate': 'assets/tomate.png',
    'Pomme de terre': 'assets/poTerre.png',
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
          _titre('Explorez vos plantes'),

          const SizedBox(height: 12),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final nom in plantes)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: _cartePlante(nom, _images[nom]),
                  ),
                ),
            ],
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
  Widget _cartePlante(String nom, String? image) {
    const imageParDefaut = ColoredBox(
      color: vertClair,
      child: Center(
        child: Icon(
          Icons.eco,
          color: vert,
          size: 45,
        ),
      ),
    );

    return Card(
      color: Colors.white,
      elevation: 2,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),

      child: InkWell(
        onTap: () => _choisirPlante(nom),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.5,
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
              padding: const EdgeInsets.all(12),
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
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Conseils de prévention',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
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
