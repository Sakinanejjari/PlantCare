import 'package:flutter/material.dart';
import 'conseils_page.dart';

// Couleurs principales
const darkGreen = Color(0xFF07351C);
const lightGreen = Color(0xFF559B08);
const softBlack = Color(0xFF292929);

class AccueilPage extends StatelessWidget {
  const AccueilPage({
    super.key,
    required this.onRegister,
    required this.onLogin,
    this.onCamera,
    this.onGallery,
    this.onConseils,
    this.onProfile,
    this.onHome,
  });

  // Actions de navigation
  final VoidCallback onRegister;
  final VoidCallback onLogin;
  final VoidCallback? onCamera;
  final VoidCallback? onGallery;
  final VoidCallback? onConseils;
  final VoidCallback? onProfile;
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Adapter la page à la taille de l'écran
          final desktop = constraints.maxWidth >= 800;

          return desktop
              ? SafeArea(child: _desktop(context))
              : _mobile(context);
        },
      ),
    );
  }

  // Affichage sur téléphone
  Widget _mobile(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final hauteur = constraints.maxHeight;
        final largeur = constraints.maxWidth;

        // Adapter les dimensions du contenu
        final hauteurPage = hauteur < 600 ? 600.0 : hauteur;
        final espace = largeur * 0.035;

        return SingleChildScrollView(
          child: SizedBox(
            width: double.infinity,
            height: hauteurPage,

            child: Stack(
              children: [
                // Fond de la page
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFFFFFEFA),
                          Color(0xFFDDFBE7),
                        ],
                      ),
                    ),
                  ),
                ),

                // Image avec le cadre de scan intégré
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: hauteurPage * 0.81,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/HomePage.png',
                        fit: BoxFit.fill,
                      ),

                      // Transition entre l'image et le fond
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.transparent,
                              Color(0x99EFFBEF),
                              Color(0xFFF0FCEF),
                            ],
                            stops: [
                              0.0,
                              0.79,
                              0.90,
                              1.0,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Logo et bouton retour
                Positioned(
                  top: 0,
                  left: espace,
                  right: espace,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 15),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 19,
                                backgroundColor: Colors.white,
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  onPressed: () {
                                    Navigator.maybePop(context);
                                  },
                                  icon: const Icon(
                                    Icons.arrow_back_ios_new,
                                    color: darkGreen,
                                    size: 17,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              Expanded(
                                child: Center(
                                  child: _logo(23, true),
                                ),
                              ),

                              const SizedBox(width: 8),

                              _status('IA prête'),
                            ],
                          ),

                          const SizedBox(height: 15),

                          // État de la détection
                          Row(
                            children: [
                              _status('Feuille détectée'),

                              const Expanded(
                                child: Divider(
                                  color: Colors.white38,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Titre et description
                Positioned(
                  top: hauteurPage * 0.64,
                  left: espace,
                  right: espace,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _titre(true),
                      ),

                      const SizedBox(height: 6),

                      _description(14),
                    ],
                  ),
                ),

                // Conseils et navigation
                Positioned(
                  bottom: 0,
                  left: espace,
                  right: espace,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: Column(
                        children: [
                          _conseils(context),

                          const SizedBox(height: 14),

                          _barreMobile(context),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Affichage sur ordinateur
  Widget _desktop(BuildContext context) {
    final largeur = MediaQuery.of(context).size.width;

    return SingleChildScrollView(
      child: Column(
        children: [
          // Barre de navigation
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                _logo(34, false),

                const SizedBox(width: 20),

                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      children: [
                        // Ouvrir la page des conseils
                        _navigation(
                          'Conseils',
                          Icons.check_circle_outline,
                          () => _ouvrirConseils(context),
                        ),

                        _navigation(
                          'Galerie',
                          Icons.image_outlined,
                          onGallery,
                        ),

                        _navigation(
                          'Caméra',
                          Icons.camera_alt_outlined,
                          onCamera,
                        ),

                        _navigation(
                          'Accueil',
                          Icons.home_outlined,
                          onHome,
                        ),
                      ],
                    ),
                  ),
                ),

                // Bouton profil
                CircleAvatar(
                  radius: 25,
                  backgroundColor: const Color(0xFFE5E5E5),
                  child: _icone(
                    Icons.person_outline,
                    () => _ouvrirProfil(context),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // Contenu principal
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: largeur * 0.035,
              vertical: 20,
            ),
            child: Row(
              children: [
                // Partie gauche
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 520,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _badge('INNOVATION BOTANIQUE'),

                              const SizedBox(width: 12),

                              _badge('DIAGNOSTIC EN UN CLIC'),
                            ],
                          ),

                          const SizedBox(height: 40),

                          _titre(false),

                          const SizedBox(height: 22),

                          _description(22),

                          const SizedBox(height: 55),

                          // Boutons principaux
                          Row(
                            children: [
                              Expanded(
                                child: _bouton(
                                  'Prendre une photo',
                                  Icons.camera_alt_outlined,
                                  onCamera,
                                  true,
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: _bouton(
                                  'Importer une image',
                                  Icons.image_outlined,
                                  onGallery,
                                  false,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(width: largeur * 0.035),

                // Image à droite
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 20,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: AspectRatio(
                        aspectRatio: 1.43,
                        child: Image.asset(
                          'assets/HomePage2.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Logo de l'application
  Widget _logo(double taille, bool mobile) {
    final couleur = mobile ? Colors.white : Colors.black;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.spa,
            color: couleur,
            size: taille,
          ),

          const SizedBox(width: 5),

          Text.rich(
            TextSpan(
              text: 'Plant',
              children: [
                TextSpan(
                  text: 'Care',
                  style: TextStyle(
                    color: mobile
                        ? const Color(0xFFB1F51B)
                        : const Color(0xFF48ED10),
                  ),
                ),
              ],
            ),
            style: TextStyle(
              color: couleur,
              fontSize: taille,
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
            ),
          ),
        ],
      ),
    );
  }

  // Titre principal
  Widget _titre(bool mobile) {
    return Text(
      mobile
          ? 'Analysez une feuille'
          : 'Analysez une\nfeuille.',
      style: TextStyle(
        fontSize: mobile ? 28 : 64,
        color: Colors.black,
        fontWeight: FontWeight.bold,
        height: 1.05,
        letterSpacing: mobile ? -0.8 : -2,
      ),
    );
  }

  // Description de la page
  Widget _description(double taille) {
    return Text(
      'Prenez une photo ou choisissez-en une.',
      style: TextStyle(
        fontSize: taille,
        color: softBlack,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  // Badges sur ordinateur
  Widget _badge(String texte) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBE7),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.circle,
            color: Color(0xFFFFD900),
            size: 9,
          ),

          const SizedBox(width: 7),

          Text(
            texte,
            style: const TextStyle(
              color: softBlack,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Statut de détection sur téléphone
  Widget _status(String texte) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xCCFFFFFF),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.circle,
            color: Color(0xFFA5ED00),
            size: 7,
          ),

          const SizedBox(width: 5),

          Text(
            texte,
            style: const TextStyle(
              color: darkGreen,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Bouton de navigation sur ordinateur
  Widget _navigation(
    String texte,
    IconData icone,
    VoidCallback? action,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: TextButton.icon(
        onPressed: action,
        style: TextButton.styleFrom(
          backgroundColor: const Color(0xFFF7FAF5),
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 15,
          ),
          shape: const StadiumBorder(),
        ),
        icon: Icon(
          icone,
          color: darkGreen,
          size: 18,
        ),
        label: Text(
          texte,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // Bouton réutilisable
  Widget _bouton(
    String texte,
    IconData icone,
    VoidCallback? action,
    bool principal,
  ) {
    final couleur = principal ? Colors.white : darkGreen;

    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),

        // Dégradé selon le type du bouton
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: principal
              ? const [
                  Color(0xFF75D31C),
                  Color(0xFF16A000),
                  Color(0xFF008800),
                ]
              : const [
                  Color(0xFFFAFDF8),
                  Color(0xFFF2FDE9),
                  Color(0xFFEAFBDD),
                ],
        ),
      ),

      child: TextButton(
        onPressed: action,
        style: TextButton.styleFrom(
          shape: const StadiumBorder(),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icone,
                color: couleur,
                size: 22,
              ),

              const SizedBox(width: 8),

              Text(
                texte,
                style: TextStyle(
                  color: couleur,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Bouton des conseils
  Widget _conseils(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: const Color(0xFF83F000),
          width: 1.5,
        ),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF367A57),
            Color(0xFF085A32),
            Color(0xFF399D00),
          ],
        ),
      ),

      child: TextButton(
        // Aller vers la page des conseils
        onPressed: () => _ouvrirConseils(context),

        style: TextButton.styleFrom(
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 7,
          ),
        ),

        child: const Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: Color(0xFF00492C),
              child: Icon(
                Icons.menu_book_rounded,
                color: Color(0xFFC3FF91),
                size: 20,
              ),
            ),

            SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Conseils',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 3),

                  Text(
                    'Cadrez la feuille en lumière naturelle.',
                    style: TextStyle(
                      color: Color(0xFFD6FBC6),
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),

            CircleAvatar(
              radius: 19,
              backgroundColor: Color(0xFF347700),
              child: Icon(
                Icons.chevron_right,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Barre de navigation sur téléphone
  Widget _barreMobile(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 65,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // Accueil
          _icone(Icons.home_outlined, onHome),

          // Caméra avec bouton blanc et ombre
          Container(
            width: 50,
            height: 50,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: IconButton(
              onPressed: onCamera,
              icon: const Icon(
                Icons.camera_alt_outlined,
                color: darkGreen,
                size: 27,
              ),
            ),
          ),

          // Galerie
          _icone(Icons.image_outlined, onGallery),

          // Profil
          _icone(
            Icons.person_outline,
            () => _ouvrirProfil(context),
          ),
        ],
      ),
    );
  }

  // Icône réutilisable
  Widget _icone(IconData icone, VoidCallback? action) {
    return IconButton(
      onPressed: action,
      icon: Icon(
        icone,
        color: darkGreen,
        size: 25,
      ),
    );
  }

  // Ouvrir le profil
  void _ouvrirProfil(BuildContext context) {
    if (onProfile != null) {
      onProfile!();
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _logo(30, false),

                const SizedBox(height: 20),

                _bouton(
                  'Créer un compte',
                  Icons.person_add,
                  () {
                    Navigator.pop(context);
                    onRegister();
                  },
                  true,
                ),

                const SizedBox(height: 12),

                _bouton(
                  'Se connecter',
                  Icons.login,
                  () {
                    Navigator.pop(context);
                    onLogin();
                  },
                  false,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Ouvrir la page des conseils
  void _ouvrirConseils(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConseilsPage(),
      ),
    );
  }
}