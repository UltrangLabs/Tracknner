// Convierte las siluetas de las mascotas (un color sobre fondo blanco, en JPG)
// en PNG con fondo transparente.
//
// Uso: dart run tool/remove_white_background.dart <imagen.jpg>...
// Cada imagen se guarda junto a la original con extensión .png.
import 'dart:io';

import 'package:image/image.dart' as img;

/// Píxeles del borde que se descartan: las imágenes traen un marco gris.
const int _frameWidth = 4;

/// Por debajo de esta opacidad el píxel es ruido del JPG sobre el blanco.
const double _noiseOpacity = 0.06;

/// Por encima de esta opacidad el píxel es parte sólida de la silueta.
const double _solidOpacity = 0.94;

/// Un píxel cuenta para el color de la silueta si algún canal no supera esto.
const int _silhouetteChannelMax = 200;

const int _white = 255;
const int _opaque = 255;

void main(List<String> paths) {
  if (paths.isEmpty) {
    stderr.writeln(
      'Uso: dart run tool/remove_white_background.dart <imagen>...',
    );
    exitCode = 64;
    return;
  }

  for (final path in paths) {
    final img.Image source = img.decodeImage(File(path).readAsBytesSync())!;
    final img.Image result = _removeWhite(source);
    final String output = path.replaceAll(RegExp(r'\.[^.]+$'), '.png');

    File(output).writeAsBytesSync(img.encodePng(result));
    stdout.writeln('$path → $output');
  }
}

img.Image _removeWhite(img.Image source) {
  final ({int r, int g, int b}) silhouette = _silhouetteColor(source);
  final img.Image result = img.Image(
    width: source.width,
    height: source.height,
    numChannels: 4,
  );

  for (final pixel in source) {
    final double opacity = _isFrame(pixel.x, pixel.y, source)
        ? 0
        : _opacityOf(pixel, silhouette);
    if (opacity == 0) continue;

    // Se quita el blanco que el suavizado mezcló con el color, así cada tono
    // de la silueta (sombras incluidas) conserva su color.
    result.setPixelRgba(
      pixel.x,
      pixel.y,
      _unmixWhite(pixel.r, opacity),
      _unmixWhite(pixel.g, opacity),
      _unmixWhite(pixel.b, opacity),
      (opacity * _opaque).round(),
    );
  }

  return result;
}

bool _isFrame(int x, int y, img.Image image) {
  return x < _frameWidth ||
      y < _frameWidth ||
      x >= image.width - _frameWidth ||
      y >= image.height - _frameWidth;
}

/// Tono principal de la silueta: la mediana de cada canal entre los píxeles
/// que no son blancos. Sirve de referencia para medir la opacidad del
/// suavizado; las sombras, más oscuras, quedan sólidas.
({int r, int g, int b}) _silhouetteColor(img.Image image) {
  final List<int> reds = List.filled(_white + 1, 0);
  final List<int> greens = List.filled(_white + 1, 0);
  final List<int> blues = List.filled(_white + 1, 0);
  int count = 0;

  for (final pixel in image) {
    final bool isSilhouette =
        pixel.r <= _silhouetteChannelMax ||
        pixel.g <= _silhouetteChannelMax ||
        pixel.b <= _silhouetteChannelMax;
    if (!isSilhouette || _isFrame(pixel.x, pixel.y, image)) continue;

    reds[pixel.r.toInt()]++;
    greens[pixel.g.toInt()]++;
    blues[pixel.b.toInt()]++;
    count++;
  }

  return (
    r: _median(reds, count),
    g: _median(greens, count),
    b: _median(blues, count),
  );
}

int _median(List<int> histogram, int count) {
  int seen = 0;
  for (int value = 0; value < histogram.length; value++) {
    seen += histogram[value];
    if (seen * 2 >= count) return value;
  }

  return _white;
}

/// Cuánto se aleja el píxel del blanco hacia el color de la silueta (0 a 1).
/// Los bordes suavizados quedan semitransparentes en vez de blanquecinos.
double _opacityOf(img.Pixel pixel, ({int r, int g, int b}) silhouette) {
  final double dr = (_white - silhouette.r).toDouble();
  final double dg = (_white - silhouette.g).toDouble();
  final double db = (_white - silhouette.b).toDouble();
  final double pr = _white - pixel.r.toDouble();
  final double pg = _white - pixel.g.toDouble();
  final double pb = _white - pixel.b.toDouble();

  final double opacity =
      (pr * dr + pg * dg + pb * db) / (dr * dr + dg * dg + db * db);

  if (opacity < _noiseOpacity) return 0;
  if (opacity > _solidOpacity) return 1;
  return opacity;
}

int _unmixWhite(num channel, double opacity) {
  final double color = _white - (_white - channel) / opacity;

  return color.round().clamp(0, _white);
}
