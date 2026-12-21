import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import 'diagnostic_page.dart';

const _vert = Color(0xFF237600);
const _vertFonce = Color(0xFF07351C);
const _fond = Color(0xFFF5F8F2);
const _vertClair = Color(0xFFE5F2D9);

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

/// Retourne une image carrée 224x224 pour le module IA.
Uint8List preparerImage(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw const FormatException('Image illisible ou format non accepté.');
  }
  final image = img.bakeOrientation(decoded);
  return img.encodeJpg(img.copyResizeCropSquare(image, size: 224));
}

Future<void> _ouvrirApercu(BuildContext context, XFile photo) async {
  final original = await photo.readAsBytes();
  if (original.isEmpty) {
    throw const FormatException('Image vide.');
  }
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
  List<CameraDescription> _cameras = const [];
  int _indexCamera = 0;
  CameraController? _camera;
  String? _erreur;
  bool _permissionRefusee = false;
  bool _chargement = true;
  bool _occupe = false;

  @override
  void initState() {
    super.initState();
    _initialiser();
  }

  Future<void> _initialiser() async {
    setState(() {
      _chargement = true;
      _erreur = null;
      _permissionRefusee = false;
    });

    try {
      final cameras = await availableCameras();
      if (!mounted) return;

      if (cameras.isEmpty) {
        setState(() {
          _cameras = const [];
          _erreur =
              'Aucune caméra n’a été détectée sur cet appareil. '
              'Vous pouvez importer une photo depuis la galerie.';
          _chargement = false;
        });
        return;
      }

      final indexArriere = cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      _cameras = cameras;
      _indexCamera = indexArriere >= 0 ? indexArriere : 0;

      await _ouvrirController(_cameras[_indexCamera]);
    } catch (e) {
      if (!mounted) return;
      final infos = _formatterErreurCamera(e);
      setState(() {
        _erreur = infos.message;
        _permissionRefusee = infos.permissionRefusee;
        _chargement = false;
      });
    }
  }

  Future<void> _ouvrirController(CameraDescription description) async {
    final ancien = _camera;
    _camera = null;
    await ancien?.dispose();

    // Essaye high, puis bascule automatiquement vers medium (utile pour certaines
    // webcams sous Chrome).
    Object? derniereErreur;
    for (final preset in const [
      ResolutionPreset.high,
      ResolutionPreset.medium,
      ResolutionPreset.low,
    ]) {
      final controller = CameraController(
        description,
        preset,
        enableAudio: false,
      );
      try {
        await controller.initialize();
        if (!mounted) {
          await controller.dispose();
          return;
        }
        setState(() {
          _camera = controller;
          _chargement = false;
          _erreur = null;
        });
        return;
      } catch (e) {
        derniereErreur = e;
        await controller.dispose();
        final infos = _formatterErreurCamera(e);
        if (infos.permissionRefusee) rethrow;
      }
    }

    if (derniereErreur != null) {
      throw derniereErreur;
    }
  }

  Future<void> _changerCamera() async {
    if (_cameras.length < 2 || _occupe || _chargement) return;
    setState(() {
      _chargement = true;
      _indexCamera = (_indexCamera + 1) % _cameras.length;
    });
    try {
      await _ouvrirController(_cameras[_indexCamera]);
    } catch (e) {
      if (!mounted) return;
      final infos = _formatterErreurCamera(e);
      setState(() {
        _erreur = infos.message;
        _permissionRefusee = infos.permissionRefusee;
        _chargement = false;
      });
    }
  }

  ({String message, bool permissionRefusee}) _formatterErreurCamera(Object e) {
    final texte = e.toString().toLowerCase();
    final code = e is CameraException ? e.code.toLowerCase() : '';

    final refusee = code.contains('accessdenied') ||
        code.contains('permission') ||
        texte.contains('notallowederror') ||
        texte.contains('permission denied') ||
        texte.contains('access denied');

    if (refusee) {
      return (
        message: 'Autorisation caméra refusée. Autorisez l’accès à la caméra '
            'dans les paramètres du navigateur (icône à gauche de l’URL), puis '
            'cliquez sur « Réessayer ». Vous pouvez aussi importer une image.',
        permissionRefusee: true,
      );
    }

    if (texte.contains('notfounderror') || texte.contains('no camera')) {
      return (
        message: 'Aucune caméra disponible sur cet appareil. '
            'Importez une image depuis la galerie.',
        permissionRefusee: false,
      );
    }

    if (texte.contains('notreadableerror') || texte.contains('in use')) {
      return (
        message: 'La caméra est déjà utilisée par une autre application. '
            'Fermez-la puis cliquez sur « Réessayer ».',
        permissionRefusee: false,
      );
    }

    return (
      message: 'Caméra indisponible : $e',
      permissionRefusee: false,
    );
  }

  Future<void> _capturer() async {
    final controller = _camera;
    if (controller == null || !controller.value.isInitialized || _occupe) {
      return;
    }

    setState(() => _occupe = true);
    try {
      final photo = await controller.takePicture();
      if (!mounted) return;
      await _ouvrirApercu(context, photo);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible de capturer la photo : $e')),
      );
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  Future<void> _importerDepuisGalerie() async {
    if (_occupe) return;
    setState(() => _occupe = true);
    try {
      await ouvrirGalerie(context);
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
    final controller = _camera;

    return Scaffold(
      backgroundColor: _fond,
      appBar: AppBar(
        backgroundColor: _fond,
        surfaceTintColor: Colors.transparent,
        foregroundColor: _vertFonce,
        elevation: 0,
        title: const Text(
          'Photo de la feuille',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_cameras.length > 1)
            IconButton(
              tooltip: 'Changer de caméra',
              onPressed: _chargement || _occupe ? null : _changerCamera,
              icon: const Icon(Icons.cameraswitch_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: _construireContenu(controller),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      if (_erreur == null)
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: _vert,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
                          ),
                          onPressed: controller == null || _occupe || _chargement
                              ? null
                              : _capturer,
                          icon: _occupe
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.camera_alt),
                          label: Text(
                            _occupe ? 'Capture...' : 'Capturer',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        )
                      else
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: _vert,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 14,
                            ),
                          ),
                          onPressed: _initialiser,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Réessayer'),
                        ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                        ),
                        onPressed: _occupe ? null : _importerDepuisGalerie,
                        icon: const Icon(Icons.image_outlined, color: _vert),
                        label: const Text(
                          'Importer depuis la galerie',
                          style: TextStyle(color: _vert),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _construireContenu(CameraController? controller) {
    if (_chargement) {
      return const ColoredBox(
        color: Colors.white,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: _vert),
              SizedBox(height: 14),
              Text(
                'Activation de la caméra...',
                style: TextStyle(color: _vertFonce, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    }

    if (_erreur != null) {
      return ColoredBox(
        color: Colors.white,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: _vertClair,
                  child: Icon(
                    _permissionRefusee
                        ? Icons.no_photography_outlined
                        : Icons.videocam_off_outlined,
                    size: 30,
                    color: _vert,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _permissionRefusee
                      ? 'Autorisation caméra requise'
                      : 'Caméra indisponible',
                  style: const TextStyle(
                    color: _vertFonce,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _erreur!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (controller == null || !controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator(color: _vert));
    }

    return Center(child: CameraPreview(controller));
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
      backgroundColor: _fond,
      appBar: AppBar(
        backgroundColor: _fond,
        surfaceTintColor: Colors.transparent,
        foregroundColor: _vertFonce,
        elevation: 0,
        title: const Text(
          'Aperçu',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Center(
                        child: Image.memory(
                          original,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.refresh, color: _vert),
                        label: const Text(
                          'Reprendre',
                          style: TextStyle(color: _vert),
                        ),
                      ),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: _vert,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 26,
                            vertical: 14,
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DiagnosticPage(imageBytes: original),
                            ),
                          );
                        },
                        icon: const Icon(Icons.analytics_outlined),
                        label: const Text(
                          'Analyser',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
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
