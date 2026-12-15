import 'package:flutter/material.dart';
import 'auth_provider.dart';
import 'acceuil_page.dart';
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
  bool? register;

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
                  title: const Text('Profil'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Annuler'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Déconnexion'),
                    ),
                  ],
                ),
              );

              if (logout == true && mounted) {
                setState(() => register = null);
                await auth.deconnexion();
              }
            },
          );
        }

        if (register != null) {
          return AuthForm(
            key: ValueKey(register),
            register: register!,
            onBack: () {
              setState(() => register = null);
            },
            onSwitch: () {
              setState(() => register = !register!);
            },
          );
        }

        return AccueilPage(
          onRegister: () {
            setState(() => register = true);
          },
          onLogin: () {
            setState(() => register = false);
          },
        );
      },
    );
  }
}
