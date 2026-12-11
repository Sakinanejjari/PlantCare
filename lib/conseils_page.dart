import 'package:flutter/material.dart';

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

  // Liste des plantes disponibles
  static const _plantes = {
    'Tomate': 'assets/tomate.png',
    'Pomme de terre': 'assets/poTerre.png',
  };

  final _recherche = TextEditingController();

  String? _plante;
  _Maladie? _selection;

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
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

                // Afficher les résultats ou les conseils
                if (fiche == null)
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

  // Recherche des plantes et des maladies
  Widget _resultats() {
    final mot = _recherche.text.trim().toLowerCase();

    final plantes = _plantes.keys.where((nom) {
      return nom.toLowerCase().contains(mot);
    }).toList();

    final maladies = _maladies.where((m) {
      if (_plante != null && m.plante != _plante) {
        return false;
      }

      return '${m.nom} ${m.plante}'
          .toLowerCase()
          .contains(mot);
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
                    child: _cartePlante(nom, _plantes[nom]!),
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

          for (final m in maladies)
            _carteMaladie(m),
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
  Widget _cartePlante(String nom, String image) {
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
              child: Image.asset(
                image,
                fit: BoxFit.cover,

                errorBuilder: (context, error, stackTrace) {
                  return const ColoredBox(
                    color: vertClair,
                    child: Icon(
                      Icons.eco,
                      color: vert,
                      size: 45,
                    ),
                  );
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
  Widget _carteMaladie(_Maladie m) {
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
          m.nom,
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

  // Fiche de prévention d'une maladie
  Widget _ficheConseils(_Maladie m) {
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
                m.nom,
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

              const Divider(height: 30),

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

  // Style commun des rubriques de conseils
  Widget _information(
    IconData icone,
    String titre,
    String contenu,
  ) {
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

// Modèle représentant une maladie
class _Maladie {
  final String plante;
  final String nom;
  final String arrosage;
  final String entretien;
  final String surveillance;
  final String hygiene;
  final String prevention;
  final String source;

  const _Maladie({
    required this.plante,
    required this.nom,
    required this.arrosage,
    required this.entretien,
    required this.surveillance,
    required this.hygiene,
    required this.prevention,
    required this.source,
  });
}

// Liste des maladies et conseils de prévention
const _maladies = [
  _Maladie(
    plante: 'Tomate',
    nom: 'Alternariose',

    arrosage:
        'Arrosez au pied des plants sans mouiller les feuilles.',

    entretien:
        'Paillez le sol et espacez les plants pour laisser circuler l’air.',

    surveillance:
        'Vérifiez régulièrement les feuilles du bas.',

    hygiene:
        'Retirez les feuilles atteintes et nettoyez les outils utilisés.',

    prevention:
        'Alternez les cultures et choisissez des variétés résistantes.',

    source: 'Université du Minnesota',
  ),

  _Maladie(
    plante: 'Tomate',
    nom: 'Mildiou',

    arrosage:
        'Arrosez de préférence le matin pour garder le feuillage sec.',

    entretien:
        'Espacez les plants et utilisez des tuteurs pour faciliter l’aération.',

    surveillance:
        'Surveillez les feuilles, surtout pendant les périodes humides.',

    hygiene:
        'Éliminez les plants infectés pour protéger les autres.',

    prevention:
        'Choisissez des plants sains et des variétés résistantes.',

    source: 'Université du Connecticut',
  ),

  _Maladie(
    plante: 'Pomme de terre',
    nom: 'Alternariose',

    arrosage:
        'Arrosez directement le sol en évitant de mouiller le feuillage.',

    entretien:
        'Assurez une fertilisation équilibrée et espacez les plants.',

    surveillance:
        'Examinez régulièrement les feuilles pour repérer les premières taches.',

    hygiene:
        'Retirez les résidus de plantes malades après la récolte.',

    prevention:
        'Évitez de cultiver des pommes de terre ou des tomates '
        'au même endroit plusieurs années de suite.',

    source: 'Université du Minnesota',
  ),

  _Maladie(
    plante: 'Pomme de terre',
    nom: 'Mildiou',

    arrosage:
        'Évitez de laisser les feuilles humides pendant longtemps.',

    entretien:
        'Ramenez de la terre autour des plants pour protéger les tubercules.',

    surveillance:
        'Inspectez les plants régulièrement, notamment par temps humide.',

    hygiene:
        'Éliminez les tubercules infectés et les repousses spontanées.',

    prevention:
        'Utilisez des tubercules de plantation certifiés sains.',

    source: 'Université du Connecticut',
  ),
];