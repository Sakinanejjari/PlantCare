import 'package:flutter/material.dart';
import 'auth_provider.dart';

class AuthForm extends StatefulWidget {
  const AuthForm({
    super.key,
    required this.register,
    this.onBack,
    required this.onSwitch,
  });

  final bool register;
  final VoidCallback? onBack;
  final VoidCallback onSwitch;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final form = GlobalKey<FormState>();

  final nom = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  DateTime? naissance;

  bool busy = false;
  bool obscure = true;

  String? error;

  static const darkGreen = Color(0xFF07351C);
  static const lime = Color(0xFFB6F500);

  @override
  void dispose() {
    nom.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  // INSCRIPTION ET CONNEXION

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) {
      return;
    }

    if (widget.register && naissance == null) {
      setState(() {
        error = 'Choisissez votre date de naissance.';
      });
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      busy = true;
      error = null;
    });

    try {
      final String? result;

      if (widget.register) {
        result = await auth.inscription(
          nom: nom.text,
          email: email.text,
          password: password.text,
          dateNaissance: naissance!,
        );
      } else {
        result = await auth.login(
          email.text,
          password.text,
        );
      }

      if (!mounted) return;

      setState(() {
        error = result;
      });
    } catch (e) {
      debugPrint('Erreur authentification : $e');

      if (!mounted) return;

      setState(() {
        error = 'Erreur de connexion à la base de données.';
      });
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  // DATE DE NAISSANCE

  Future<void> choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: naissance ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Date de naissance',
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );

    if (date != null && mounted) {
      setState(() {
        naissance = date;
        error = null;
      });
    }
  }

  // DESIGN DES CHAMPS

  InputDecoration decoration(
    String label,
    IconData icon, {
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,

      prefixIcon: Icon(
        icon,
        color: darkGreen,
      ),

      suffixIcon: suffix,

      filled: true,
      fillColor: const Color(0xFFF5FAEF),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFF65B900),
          width: 2,
        ),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 460,
              ),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // LOGO

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '🌱',
                        style: TextStyle(fontSize: 48),
                      ),

                      SizedBox(width: 8),

                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Plant',
                              style: TextStyle(
                                color: darkGreen,
                              ),
                            ),

                            TextSpan(
                              text: 'Care',
                              style: TextStyle(
                                color: lime,
                              ),
                            ),
                          ],
                        ),
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  Container(
                    padding: const EdgeInsets.all(26),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),

                      border: Border.all(
                        color: const Color(0xFFE4EBDD),
                      ),

                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 30,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),

                    child: Form(
                      key: form,

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.stretch,

                        children: [
                          if (widget.onBack != null)
                            Align(
                              alignment: Alignment.centerLeft,

                              child: IconButton(
                                onPressed: busy ? null : widget.onBack,

                                icon: const Icon(
                                  Icons.arrow_back,
                                  color: darkGreen,
                                ),
                              ),
                            ),

                          Text(
                            widget.register
                                ? 'Créer un compte'
                                : 'Se connecter',

                            textAlign: TextAlign.center,

                            style: const TextStyle(
                              color: darkGreen,
                              fontSize: 29,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            widget.register
                                ? 'Rejoignez PlantCare'
                                : 'Bienvenue sur PlantCare',

                            textAlign: TextAlign.center,

                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 15,
                            ),
                          ),

                          const SizedBox(height: 28),

                          // NOM COMPLET

                          if (widget.register) ...[
                            TextFormField(
                              controller: nom,
                              enabled: !busy,

                              textCapitalization:
                                  TextCapitalization.words,

                              decoration: decoration(
                                'Nom complet',
                                Icons.person_outline,
                              ),

                              validator: (value) {
                                if ((value ?? '').trim().isEmpty) {
                                  return 'Entrez votre nom complet.';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 16),
                          ],

                          // EMAIL

                          TextFormField(
                            controller: email,
                            enabled: !busy,

                            keyboardType:
                                TextInputType.emailAddress,

                            decoration: decoration(
                              'Adresse e-mail',
                              Icons.email_outlined,
                            ),

                            validator: (value) {
                              final valid = RegExp(
                                r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                              ).hasMatch((value ?? '').trim());

                              return valid
                                  ? null
                                  : 'Adresse e-mail invalide.';
                            },
                          ),

                          const SizedBox(height: 16),

                          // MOT DE PASSE

                          TextFormField(
                            controller: password,
                            enabled: !busy,
                            obscureText: obscure,

                            decoration: decoration(
                              'Mot de passe',
                              Icons.lock_outline,

                              suffix: IconButton(
                                onPressed: () {
                                  setState(() {
                                    obscure = !obscure;
                                  });
                                },

                                icon: Icon(
                                  obscure
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                              ),
                            ),

                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Entrez votre mot de passe.';
                              }

                              if (widget.register &&
                                  value.length < 6) {
                                return 'Minimum 6 caractères.';
                              }

                              return null;
                            },
                          ),

                          // DATE DE NAISSANCE

                          if (widget.register) ...[
                            const SizedBox(height: 16),

                            InkWell(
                              onTap: busy ? null : choisirDate,

                              child: InputDecorator(
                                decoration: decoration(
                                  'Date de naissance',
                                  Icons.calendar_today_outlined,
                                ),

                                child: Text(
                                  naissance == null
                                      ? 'Choisir une date'
                                      : '${naissance!.day}/'
                                        '${naissance!.month}/'
                                        '${naissance!.year}',
                                ),
                              ),
                            ),
                          ],

                          // MESSAGE D'ERREUR

                          if (error != null) ...[
                            const SizedBox(height: 16),

                            Container(
                              padding: const EdgeInsets.all(12),

                              decoration: BoxDecoration(
                                color: const Color(0xFFFFEEEE),
                                borderRadius:
                                    BorderRadius.circular(12),
                              ),

                              child: Text(
                                error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 28),

                          // BOUTON

                          Container(
                            height: 55,

                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(30),

                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,

                                colors: [
                                  Color(0xFFA8EF19),
                                  Color(0xFF59AE00),
                                  Color(0xFF237600),
                                ],
                              ),

                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x4465B900),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),

                            child: ElevatedButton(
                              onPressed: busy ? null : submit,

                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    Colors.transparent,

                                shadowColor: Colors.transparent,
                                foregroundColor: Colors.white,

                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(30),
                                ),
                              ),

                              child: busy
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child:
                                          CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      widget.register
                                          ? 'Créer un compte'
                                          : 'Se connecter',

                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          TextButton(
                            onPressed:
                                busy ? null : widget.onSwitch,

                            child: Text(
                              widget.register
                                  ? 'Déjà un compte ? Se connecter'
                                  : 'Pas encore de compte ? S’inscrire',

                              textAlign: TextAlign.center,

                              style: const TextStyle(
                                color: darkGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}