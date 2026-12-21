import 'package:flutter/material.dart';
import 'auth_provider.dart';
import 'auth_page.dart';
import 'plant_care_home.dart';
import 'conseils_page.dart';
import 'camera_page.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await auth.lancement();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PlantCare',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF237600),
        fontFamily: 'Roboto',
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool register = false;

  void message(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title : fonctionnalité à connecter.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: auth,
      builder: (context, child) {
        if (auth.isConnected) {
          return PlantCareHome(
           onCamera: () => ouvrirCamera(context),
            onGallery: () => ouvrirGalerie(context),
            onTips: () {
            Navigator.push(
            context,
            MaterialPageRoute(
            builder: (context) => const ConseilsPage(),
            ),
            );
            },
            onProfile: () async {
              final logout = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(0xFFE5F2D9),
                        child: Icon(Icons.person, color: Color(0xFF237600)),
                      ),
                      SizedBox(width: 12),
                      Text('Profil'),
                    ],
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.badge_outlined,
                          color: Color(0xFF237600),
                        ),
                        title: const Text(
                          'Nom',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        subtitle: Text(
                          auth.nom ?? 'Non renseigné',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.email_outlined,
                          color: Color(0xFF237600),
                        ),
                        title: const Text(
                          'E-mail',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        subtitle: Text(
                          auth.email ?? 'Non renseigné',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.cake_outlined,
                          color: Color(0xFF237600),
                        ),
                        title: const Text(
                          'Date de naissance',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        subtitle: Text(
                          auth.dateNaissance ?? 'Non renseignée',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Annuler'),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF237600),
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      icon: const Icon(Icons.logout, size: 18),
                      label: const Text('Déconnexion'),
                    ),
                  ],
                ),
              );

              if (logout == true && mounted) {
                setState(() => register = false);
                await auth.deconnexion();
              }
            },
          );
        }

        return AuthForm(
          key: ValueKey(register),
          register: register,
          onSwitch: () {
            setState(() => register = !register);
          },
        );
      },
    );
  }
}
