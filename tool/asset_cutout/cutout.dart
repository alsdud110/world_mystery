import 'dart:collection';
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Cuts a thing out of the plain background it was drawn on (the image
/// model makes no transparency): the background, reached from the picture's
/// edges, becomes transparent; a soft shadow lying on it becomes a dark,
/// see-through one; the picture is trimmed to the thing.
///
///     dart run tool/asset_cutout/cutout.dart <in.png> <out.png> [--key white|green]
///         [--bg 232] [--shadow 205] [--preview <preview.png>]
///
/// * `--key white` (the default): background = light and neutral (every
///   channel at least `--bg`, the channels within 14 of each other).
///   `--key green`: background = clearly green (for white things).
/// * `--shadow <lum>`: neutral pixels joined to the background and at least
///   this light are a shadow on it (0: none kept, they stay as drawn).
/// * `--preview`: the result laid on a dark ground, to look at.
///
/// Only pixels joined to the edge are removed: white inside the thing (a
/// sticker, a page) stays. Plain Dart; nothing here is in the game.
void main(List<String> args) {
  String? opt(String name) {
    final i = args.indexOf(name);
    return i < 0 || i + 1 >= args.length ? null : args[i + 1];
  }

  final files = [for (var i = 0; i < args.length; i++) if (!args[i].startsWith('--') && (i == 0 || !args[i - 1].startsWith('--'))) args[i]];
  if (files.length != 2) {
    stderr.writeln('usage: dart run tool/asset_cutout/cutout.dart <in.png> <out.png> [--key white|green] [--bg 232] [--shadow 205] [--preview <png>]');
    exit(64);
  }
  final green = opt('--key') == 'green';
  final bgMin = int.parse(opt('--bg') ?? '232');
  final shadowMin = int.parse(opt('--shadow') ?? '205');
  final src = img.decodeImage(File(files[0]).readAsBytesSync())!.convert(numChannels: 4);
  final (w, h) = (src.width, src.height);

  bool isBg(img.Pixel p) {
    final (r, g, b) = (p.r.toInt(), p.g.toInt(), p.b.toInt());
    if (green) return g >= 150 && g - r >= 60 && g - b >= 60;
    final lo = math.min(r, math.min(g, b));
    final hi = math.max(r, math.max(g, b));
    return lo >= bgMin && hi - lo <= 14;
  }

  bool isShadow(img.Pixel p) {
    if (green || shadowMin <= 0) return false;
    final (r, g, b) = (p.r.toInt(), p.g.toInt(), p.b.toInt());
    final lo = math.min(r, math.min(g, b));
    final hi = math.max(r, math.max(g, b));
    return lo >= shadowMin && hi - lo <= 26;
  }

  // 0: the thing, 1: background, 2: a shadow on the background.
  final kind = List<int>.filled(w * h, 0);
  final queue = Queue<int>();
  void seed(int x, int y) {
    final i = y * w + x;
    if (kind[i] == 0 && isBg(src.getPixel(x, y))) {
      kind[i] = 1;
      queue.add(i);
    }
  }

  for (var x = 0; x < w; x++) {
    seed(x, 0);
    seed(x, h - 1);
  }
  for (var y = 0; y < h; y++) {
    seed(0, y);
    seed(w - 1, y);
  }
  const steps = [(1, 0), (-1, 0), (0, 1), (0, -1)];
  while (queue.isNotEmpty) {
    final i = queue.removeFirst();
    final (x, y) = (i % w, i ~/ w);
    for (final (dx, dy) in steps) {
      final (nx, ny) = (x + dx, y + dy);
      if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
      final n = ny * w + nx;
      if (kind[n] != 0) continue;
      final p = src.getPixel(nx, ny);
      if (isBg(p)) {
        kind[n] = 1;
        queue.add(n);
      } else if (isShadow(p)) {
        kind[n] = 2;
        queue.add(n);
      }
    }
  }

  final out = img.Image(width: w, height: h, numChannels: 4);
  var (left, top, right, bottom) = (w, h, -1, -1);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = src.getPixel(x, y);
      final k = kind[y * w + x];
      if (k == 1) {
        out.setPixelRgba(x, y, 0, 0, 0, 0);
        continue;
      }
      if (k == 2) {
        // As dark as it is grey: white is nothing, the threshold a soft shade.
        final lum = (p.r + p.g + p.b) / 3;
        final a = ((255 - lum) * 1.6).clamp(0, 120).toInt();
        out.setPixelRgba(x, y, 20, 20, 24, a);
        if (a < 10) continue;
      } else {
        // An edge pixel half in the background: as see-through as it is light.
        var a = 255;
        if (!green) {
          var touches = false;
          for (final (dx, dy) in steps) {
            final (nx, ny) = (x + dx, y + dy);
            if (nx >= 0 && ny >= 0 && nx < w && ny < h && kind[ny * w + nx] == 1) touches = true;
          }
          final lo = math.min(p.r, math.min(p.g, p.b)).toInt();
          if (touches && lo >= 200) a = ((255 - lo) * 255 / 55).clamp(40, 255).toInt();
        }
        out.setPixelRgba(x, y, p.r.toInt(), p.g.toInt(), p.b.toInt(), a);
      }
      left = math.min(left, x);
      top = math.min(top, y);
      right = math.max(right, x);
      bottom = math.max(bottom, y);
    }
  }
  if (right < 0) {
    stderr.writeln('error    nothing is left of ${files[0]}: the whole picture is background');
    exit(1);
  }
  const pad = 6;
  left = math.max(0, left - pad);
  top = math.max(0, top - pad);
  right = math.min(w - 1, right + pad);
  bottom = math.min(h - 1, bottom + pad);
  final cut = img.copyCrop(out, x: left, y: top, width: right - left + 1, height: bottom - top + 1);
  File(files[1])
    ..createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(cut));
  final gone = kind.where((k) => k == 1).length * 100 ~/ (w * h);
  stdout.writeln('cut      ${files[1]}  ${cut.width}x${cut.height} (from ${w}x$h, $gone% background, ${kind.where((k) => k == 2).length} shadow pixels)');

  if (opt('--preview') case final preview?) {
    final ground = img.Image(width: cut.width, height: cut.height, numChannels: 4);
    for (final p in ground) {
      // Two grounds side by side in stripes: dark stone and warm wood.
      final dark = (p.x ~/ 64 + p.y ~/ 64).isEven;
      p.setRgba(dark ? 52 : 120, dark ? 56 : 84, dark ? 70 : 52, 255);
    }
    img.compositeImage(ground, cut);
    final small = ground.width > 640 ? img.copyResize(ground, width: 640) : ground;
    File(preview)
      ..createSync(recursive: true)
      ..writeAsBytesSync(img.encodePng(small));
  }
}
