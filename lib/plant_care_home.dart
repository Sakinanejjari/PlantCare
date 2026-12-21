import 'package:flutter/material.dart';

class PlantCareHome extends StatelessWidget {
  const PlantCareHome({
    super.key,
    required this.onCamera,
    required this.onGallery,
    required this.onProfile,
    required this.onTips,
  });

  final VoidCallback onCamera, onGallery, onProfile, onTips;

  static const vert = Color(0xFF205D12);
  static const fonce = Color(0xFF103D30);
  static const lime = Color(0xFF9CE500);
  static const pale = Color(0xFFF0F9E2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, c) => c.maxWidth >= 900
            ? _desktop(c)
            : _mobile(context),
      ),
    );
  }

  // Interface mobile
  Widget _mobile(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/HomePage.png', fit: BoxFit.fill),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              child: SizedBox(
                height: c.maxHeight < 520 ? 520 : c.maxHeight,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          _circle(
                            Icons.arrow_back_ios_new,
                            () => Navigator.maybePop(context),
                            size: 40,
                          ),
                          Expanded(
                            child: Center(child: _logo(26, true)),
                          ),
                          _badge('IA prête', true),
                        ],
                      ),

                      const SizedBox(height: 20),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: _badge('Feuille détectée', true),
                      ),

                      const Spacer(flex: 10),

                      _titre(true),
                      const SizedBox(height: 5),
                      _sousTitre(true),

                      const Spacer(),

                      _conseils(),

                      const SizedBox(height: 16),

                      _navigation(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Bouton Conseils
  Widget _conseils() {
    return _button(
      onTips,
      const [
        Color(0xFF003B32),
        Color(0xFF125522),
        Color(0xFF489900),
      ],
      Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: Color(0xFF003B32),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.menu_book_outlined,
              color: Color(0xFFB6F99A),
              size: 24,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _text('Conseils', 17, Colors.white, true),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: _text(
                    'Cadrez la feuille en lumière naturelle.',
                    12,
                    Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Container(
            width: 50,
            height: 50,
            decoration: const BoxDecoration(
              color: Color(0xFF286500),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chevron_right_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
        ],
      ),
      height: 64,
      border: lime,
    );
  }

  // Navigation mobile
  Widget _navigation() {
    return Container(
      height: 78,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: Colors.white),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _circle(
            Icons.home_outlined,
            () {},
            color: Colors.transparent,
          ),
          _circle(
            Icons.camera_alt_outlined,
            onCamera,
            size: 65,
          ),
          _circle(
            Icons.image_outlined,
            onGallery,
            color: Colors.transparent,
          ),
          _circle(
            Icons.person_outline,
            onProfile,
            color: Colors.transparent,
          ),
        ],
      ),
    );
  }

  // Interface ordinateur
  Widget _desktop(BoxConstraints c) {
    final w = c.maxWidth;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(25),
            child: Row(
              children: [
                _logo(34),
                const SizedBox(width: 25),

                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        children: [
                          _nav(
                            'Conseils',
                            Icons.check_circle_outline,
                            onTips,
                          ),
                          _nav(
                            'Galerie',
                            Icons.image_outlined,
                            onGallery,
                          ),
                          _nav(
                            'Caméra',
                            Icons.camera_alt_outlined,
                            onCamera,
                          ),
                          _nav(
                            'Accueil',
                            Icons.home_outlined,
                            () {},
                          ),
                          _circle(
                            Icons.person_outline,
                            onProfile,
                            size: 55,
                            color: const Color(0xFFD8F9A5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.045,
                vertical: 25,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 48,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: 750,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _badge('INNOVATION BOTANIQUE'),
                                const SizedBox(width: 15),
                                _badge('DIAGNOSTIC EN UN CLIC'),
                              ],
                            ),

                            const SizedBox(height: 55),

                            _titre(false),
                            const SizedBox(height: 24),
                            _sousTitre(false),

                            const SizedBox(height: 90),

                            Row(
                              children: [
                                Expanded(
                                  child: _action(
                                    'Prendre une photo',
                                    Icons.camera_alt_outlined,
                                    onCamera,
                                  ),
                                ),

                                const SizedBox(width: 18),

                                Expanded(
                                  child: _action(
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

                  SizedBox(width: w * 0.035),

                  Expanded(
                    flex: 52,
                    child: Center(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 20,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: AspectRatio(
                            aspectRatio: 1.42,
                            child: Image.asset(
                              'assets/HomePage2.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Composants communs
  Widget _text(
    String texte,
    double size,
    Color color, [
    bool bold = false,
  ]) {
    return Text(
      texte,
      style: TextStyle(
        fontSize: size,
        color: color,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      ),
    );
  }

  Widget _titre(bool mobile) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        mobile ? 'Analysez une feuille' : 'Analysez une\nfeuille.',
        style: TextStyle(
          color: mobile ? Colors.white : vert,
          fontSize: mobile ? 32 : 88,
          fontWeight: FontWeight.w900,
          height: 1.05,
          letterSpacing: mobile ? -0.8 : -3,
          shadows: mobile
              ? const [
                  Shadow(color: Colors.black38, blurRadius: 8),
                ]
              : null,
        ),
      ),
    );
  }

  Widget _sousTitre(bool mobile) {
    return _text(
      'Prenez une photo ou choisissez-en une.',
      mobile ? 15 : 32,
      mobile ? fonce : lime,
    );
  }

  Widget _logo(double size, [bool mobile = false]) {
    final color = mobile ? Colors.white : Colors.black;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.spa_rounded, color: color, size: size),
          const SizedBox(width: 6),
          _text('Plant', size, color, true),
          _text(
            'Care',
            size,
            mobile ? lime : const Color(0xFF52D72A),
            true,
          ),
        ],
      ),
    );
  }

  Widget _badge(String texte, [bool mobile = false]) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? 10 : 20,
        vertical: mobile ? 7 : 12,
      ),
      decoration: BoxDecoration(
        color: mobile ? Colors.white70 : pale,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.circle,
            color: lime,
            size: mobile ? 9 : 15,
          ),
          const SizedBox(width: 8),
          _text(texte, mobile ? 11 : 18, fonce, true),
        ],
      ),
    );
  }

  Widget _circle(
    IconData icon,
    VoidCallback action, {
    double size = 48,
    Color color = Colors.white,
  }) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      child: IconButton(
        onPressed: action,
        icon: Icon(icon, color: fonce, size: size * 0.48),
        constraints: BoxConstraints.tightFor(
          width: size,
          height: size,
        ),
      ),
    );
  }

  Widget _nav(String texte, IconData icon, VoidCallback action) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: OutlinedButton.icon(
        onPressed: action,
        icon: Icon(icon, color: vert),
        label: _text(texte, 17, Colors.black, true),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 18,
          ),
          backgroundColor: const Color(0xFFFAFBF9),
          side: const BorderSide(color: Color(0xFFE7EAE5)),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }

  Widget _action(
    String texte,
    IconData icon,
    VoidCallback action, [
    bool principal = true,
  ]) {
    final color = principal ? Colors.white : vert;

    return _button(
      action,
      principal
          ? const [
              Color(0xFF4CA11A),
              Color(0xFF28730B),
              vert,
            ]
          : const [
              Colors.white,
              Color(0xFFF6FBF0),
              pale,
            ],
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(width: 10),
            _text(texte, 25, color, true),
          ],
        ),
      ),
      border: principal ? vert : const Color(0xFFCDE3B7),
      reflet: principal,
    );
  }

  // Bouton réutilisable avec dégradé
  Widget _button(
    VoidCallback action,
    List<Color> colors,
    Widget child, {
    double height = 80,
    Color border = vert,
    bool reflet = false,
  }) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(45),
        border: Border.all(color: border, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1407351C),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(45),
        child: Stack(
          children: [
            if (reflet)
              Positioned(
                top: 2,
                left: 18,
                right: 18,
                child: Container(
                  height: height * 0.25,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x33FFFFFF),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: action,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}