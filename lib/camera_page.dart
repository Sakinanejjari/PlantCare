import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

// ---------- Ouverture depuis l'accueil ----------

void ouvrirCamera(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const CameraPage()),
  );
}

Future<void> ouvrirGalerie(BuildContext context) async {
  try {
    final photo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
    );
    if (photo == null || !context.mounted) return;
    await _ouvrirApercu(context, photo);
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Image impossible à charger : $e')),
    );
  }
}

// ---------- Préparation de l'image ----------

// Retourne une image carrée 224x224 pour le module IA.
Uint8List preparerImage(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const FormatException('Image illisible');
  final image = img.bakeOrientation(decoded);
  return img.encodeJpg(img.copyResizeCropSquare(image, size: 224));
}

Future<void> _ouvrirApercu(BuildContext context, XFile photo) async {
  final original = await photo.readAsBytes();
  final pourIa = await compute(preparerImage, original);
  if (!context.mounted) return;
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ApercuPage(original: original, pourIa: pourIa),
    ),
  );
}

// ---------- Page caméra ----------

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _camera;
  String? _erreur;
  bool _occupe = false;

  @override
  void initState() {
    super.initState();
    _ouvrir();
  }

  Future<void> _ouvrir() async {
    try {
      final cameras = await availableCameras();
      final arriere = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        arriere,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) return controller.dispose();
      setState(() => _camera = controller);
    } catch (e) {
      if (mounted) setState(() => _erreur = 'Caméra indisponible : $e');
    }
  }

  Future<void> _capturer() async {
    if (_occupe) return;
    setState(() => _occupe = true);
    try {
      final photo = await _camera!.takePicture();
      if (!mounted) return;
      await _ouvrirApercu(context, photo);
    } catch (e) {
      if (mounted) setState(() => _erreur = 'Erreur : $e');
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Photo de la feuille')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _erreur != null
                  ? Text(_erreur!)
                  : _camera == null
                      ? const CircularProgressIndicator()
                      : CameraPreview(_camera!),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: _camera == null || _occupe ? null : _capturer,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Capturer'),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Page aperçu ----------

class ApercuPage extends StatelessWidget {
  const ApercuPage({super.key, required this.original, required this.pourIa});

  final Uint8List original;
  final Uint8List pourIa;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Aperçu')),
      body: Column(
        children: [
          Expanded(child: Center(child: Image.memory(original))),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Reprendre'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO : envoyer pourIa au module IA
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Image prête pour l'IA")),
              );
            },
            child: const Text('Analyser'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
