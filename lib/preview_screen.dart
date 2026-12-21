import 'package:flutter/material.dart';

import 'diagnostic_page.dart';
import 'image_service.dart';

class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key, required this.image});

  final PreparedImage image;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Aperçu')),
      body: Column(
        children: [
          Expanded(child: Center(child: Image.memory(image.original))),
          if (image.blurry)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text('Image floue : reprenez la photo.'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Reprendre'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DiagnosticPage(
                    imageBytes: image.original,
                    imageFloue: image.blurry,
                  ),
                ),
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
