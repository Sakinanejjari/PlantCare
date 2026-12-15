import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'image_service.dart';
import 'preview_screen.dart';

void main() => runApp(const MaterialApp(home: PlantCareCaptureScreen()));

class PlantCareCaptureScreen extends StatefulWidget {
  const PlantCareCaptureScreen({super.key});

  @override
  State<PlantCareCaptureScreen> createState() => _CaptureState();
}

class _CaptureState extends State<PlantCareCaptureScreen> {
  CameraController? _camera;
  String? _erreur;
  bool _busy = false;

  Future<void> _ouvrirCamera() async {
    final cameras = await availableCameras();
    final controller = CameraController(
      cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
    );
    await controller.initialize();
    if (!mounted) return controller.dispose();
    setState(() => _camera = controller);
  }

  Future<void> _fermerCamera() async {
    final ancienne = _camera;
    setState(() => _camera = null);
    await ancienne?.dispose();
  }

  Future<void> _capturer() async {
    final photo = await _camera!.takePicture();
    await _fermerCamera();
    await _ouvrirApercu(photo);
  }

  Future<void> _galerie() async {
    final photo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
    );
    if (photo == null) return;
    await _fermerCamera();
    await _ouvrirApercu(photo);
  }

  Future<void> _ouvrirApercu(XFile photo) async {
    final image = ImageService().prepare(await photo.readAsBytes());
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PreviewScreen(image: image)),
    );
  }

  // Empêche les doubles clics et affiche les erreurs
  Future<void> _lancer(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _erreur = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _erreur = 'Erreur : $e');
    } finally {
      if (mounted) setState(() => _busy = false);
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
              child: _camera != null
                  ? CameraPreview(_camera!)
                  : Text(_erreur ?? 'Prenez ou importez une photo'),
            ),
          ),
          ElevatedButton(
            onPressed: () =>
                _lancer(_camera == null ? _ouvrirCamera : _capturer),
            child: Text(_camera == null ? 'Ouvrir la caméra' : 'Capturer'),
          ),
          TextButton(
            onPressed: () => _lancer(_galerie),
            child: const Text('Importer depuis la galerie'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
