import 'package:flutter/material.dart';

// Couleurs principales de l'application
const darkGreen = Color(0xFF07351C);
const lightGreen = Color(0xFF559B08);

class AccueilPage extends StatelessWidget {
  const AccueilPage({
    super.key,
    required this.onRegister,
    required this.onLogin,
  });

  // Actions de navigation vers l'inscription et la connexion
  final VoidCallback onRegister;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Choisir l'affichage selon la largeur de l'écran
          final desktop = constraints.maxWidth >= 800;

          return Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(
                  desktop
                      ? 'assets/font.png'
                      : 'assets/welcome.png',
                ),
                fit: desktop ? BoxFit.cover : BoxFit.fill,
              ),
            ),
            child: SafeArea(
              child: desktop ? _desktop() : _mobile(),
            ),
          );
        },
      ),
    );
  }

  // Organisation verticale du contenu sur mobile
  Widget _mobile() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Permettre le défilement sur les petits écrans
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _logo(40),

                  // Espace réservé à la feuille de l'image de fond
                  SizedBox(height: constraints.maxHeight * 0.32),

                  Column(
                    children: [
                      _titre(32, true),

                      const SizedBox(height: 20),

                      _bouton(
                        'Créer un compte',
                        Icons.person_add,
                        onRegister,
                        true,
                      ),

                      const SizedBox(height: 12),

                      _bouton(
                        'Se connecter',
                        Icons.login,
                        onLogin,
                        false,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Affichage sur grand écran avec deux colonnes
  Widget _desktop() {
    return Padding(
      padding: const EdgeInsets.all(35),
      child: Row(
        children: [
          // Adapter la taille du contenu à l'espace disponible
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 650,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _logo(60),

                    const SizedBox(height: 40),

                    _titre(75, false),

                    const SizedBox(height: 25),

                    const Text(
                      'Photographiez une feuille pour obtenir une '
                      'première indication sur l’état de votre plante.',
                      style: TextStyle(
                        fontSize: 25,
                        color: darkGreen,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 40),

                    Row(
                      children: [
                        Expanded(
                          child: _bouton(
                            'Créer un compte',
                            Icons.person_add,
                            onRegister,
                            true,
                          ),
                        ),

                        const SizedBox(width: 15),

                        Expanded(
                          child: _bouton(
                            'Se connecter',
                            Icons.login,
                            onLogin,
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

          const SizedBox(width: 20),

          // Illustration de l'application à droite
          Expanded(
            child: Image.asset(
              'assets/mobile.png',
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _logo(double taille) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '🌱 PlantCare',
        style: TextStyle(
          color: darkGreen,
          fontSize: taille,
          fontWeight: FontWeight.bold,
          fontFamily: 'Georgia',
        ),
      ),
    );
  }

  // Adapter le texte et son alignement selon le type d'écran
  Widget _titre(double taille, bool mobile) {
    return Text.rich(
      TextSpan(
        text: mobile
            ? 'Prenez soin de vos\nplantes '
            : 'Prenez soin\nde vos plantes\n',
        children: const [
          TextSpan(
            text: 'avec l’IA.',
            style: TextStyle(
              color: lightGreen,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
      textAlign: mobile ? TextAlign.center : TextAlign.left,
      style: TextStyle(
        fontSize: taille,
        color: darkGreen,
        fontWeight: FontWeight.bold,
        fontFamily: 'Georgia',
        height: 1.1,
      ),
    );
  }

  // Bouton réutilisable pour l'inscription et la connexion
  Widget _bouton(
    String texte,
    IconData icone,
    VoidCallback action,
    bool principal,
  ) {
    final couleur = principal ? Colors.white : darkGreen;

    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: lightGreen),

        // Appliquer un dégradé différent selon le bouton
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: principal
              ? const [
                  Color(0xFF26DF43),
                  Color(0xFF009C29),
                  Color(0xFF004C1C),
                ]
              : const [
                  Color(0xFFFFFFF5),
                  Color(0xFFE6F8CF),
                  Color(0xFFD5F3B6),
                ],
        ),

        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),

      child: TextButton(
        onPressed: action,
        child: Row(
          children: [
            Icon(icone, color: couleur),

            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  texte,
                  style: TextStyle(
                    color: couleur,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            Icon(Icons.arrow_forward, color: couleur),
          ],
        ),
      ),
    );
  }
}