import 'dart:typed_data';
import 'package:image/image.dart' as img;

class PreparedImage {
  const PreparedImage(this.original, this.forAi, this.blurry);

  final Uint8List original; // l'affichage
  final Uint8List forAi; // 224x224 l module IA
  final bool blurry;
}

class ImageService {
  PreparedImage prepare(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw const FormatException('Image illisible');

    final image = img.bakeOrientation(decoded);
    final square = img.copyResizeCropSquare(image, size: 224);

    return PreparedImage(bytes, img.encodeJpg(square), _isBlurry(image));
  }

  bool _isBlurry(img.Image source) {
    final s = img.grayscale(img.copyResize(source, width: 256));
    double sum = 0, sumSq = 0;
    var n = 0;
    for (var y = 1; y < s.height - 1; y++) {
      for (var x = 1; x < s.width - 1; x++) {
        final lap = s.getPixel(x - 1, y).r +
            s.getPixel(x + 1, y).r +
            s.getPixel(x, y - 1).r +
            s.getPixel(x, y + 1).r -
            4 * s.getPixel(x, y).r;
        sum += lap;
        sumSq += lap * lap;
        n++;
      }
    }
    if (n == 0) return false;
    final mean = sum / n;
    return sumSq / n - mean * mean < 100;
  }
}
