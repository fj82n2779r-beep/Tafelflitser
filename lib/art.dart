// Tekeningen: de Flitsuil (met flitsbril), dierenhoofdjes en stickers.
// Zelfde SVG-tekeningen als in de webapp, getekend met flutter_svg.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'theme.dart';

enum OwlMood { wait, happy, help, cheer }

String hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
String hexInt(int argb) => '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

String owlSvg(OwlMood mood) {
  final up = mood == OwlMood.happy || mood == OwlMood.cheer;
  final help = mood == OwlMood.help;
  final eyes = up
      ? '<path d="M30 49q7-8 14 0M56 49q7-8 14 0" stroke="#1E2340" stroke-width="4" fill="none" stroke-linecap="round"/>'
      : '<circle cx="38" cy="${help ? 43 : 47}" r="6" fill="#1E2340"/><circle cx="64" cy="${help ? 43 : 47}" r="6" fill="#1E2340"/>'
          '<circle cx="40" cy="${help ? 41 : 45}" r="2" fill="#FFFFFF"/><circle cx="66" cy="${help ? 41 : 45}" r="2" fill="#FFFFFF"/>';
  final glint = up
      ? ''
      : '<path d="M29 38q4-3 8-2M55 38q4-3 8-2" stroke="#FFFFFF" stroke-width="2.5" fill="none" stroke-linecap="round"/>';
  final bolts = mood == OwlMood.happy
      ? ''
      : '<path d="M14 37 9 46h5l-3 8 8-11h-5l3-6z" fill="#FFC23D" stroke="#1E2340" stroke-width="1.2" stroke-linejoin="round"/>'
          '<path d="M86 37 81 46h5l-3 8 8-11h-5l3-6z" fill="#FFC23D" stroke="#1E2340" stroke-width="1.2" stroke-linejoin="round"/>';
  final beak = mood == OwlMood.cheer
      ? '<path d="M44 57h12l-6 5z" fill="#FFC23D"/><path d="M45 63h10l-5 7z" fill="#E59E00"/>'
      : '<path d="M44 57h12l-6 9z" fill="#FFC23D"/>';
  final wl = up ? ' transform="rotate(50 22 50)"' : help ? ' transform="rotate(25 22 50)"' : '';
  final wr = up ? ' transform="rotate(-50 78 50)"' : '';
  final tilt = help ? ' transform="rotate(-7 50 60)"' : '';
  final cheeks = up
      ? '<circle cx="25" cy="62" r="5" fill="#FF8FB1" fill-opacity="0.7"/><circle cx="75" cy="62" r="5" fill="#FF8FB1" fill-opacity="0.7"/>'
      : '';
  return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="-6 0 112 104"><g$tilt>'
      '<path d="M22 30 28 8 40 24ZM78 30 72 8 60 24Z" fill="#5547C8"/>'
      '<ellipse cx="18" cy="64" rx="9" ry="20" fill="#5547C8"$wl/><ellipse cx="82" cy="64" rx="9" ry="20" fill="#5547C8"$wr/>'
      '<ellipse cx="50" cy="58" rx="33" ry="38" fill="#6C5CE7"/>'
      '<ellipse cx="50" cy="74" rx="20" ry="18" fill="#EDE7FF"/>'
      '<path d="M52 64 44 77h6l-3 9 10-13h-6l3-9z" fill="#FFC23D"/>'
      '<rect x="15" y="41" width="70" height="9" rx="4" fill="#1E2340"/>'
      '<circle cx="37" cy="46" r="13" fill="#CDEBFF"/><circle cx="63" cy="46" r="13" fill="#CDEBFF"/>'
      '$eyes$glint'
      '<circle cx="37" cy="46" r="13" fill="none" stroke="#FFC23D" stroke-width="5"/><circle cx="63" cy="46" r="13" fill="none" stroke="#FFC23D" stroke-width="5"/>'
      '<path d="M47 45q3-3 6 0" stroke="#FFC23D" stroke-width="5" fill="none" stroke-linecap="round"/>'
      '$bolts$beak$cheeks'
      '<path d="M38 96h8M54 96h8" stroke="#F2A20C" stroke-width="5" stroke-linecap="round"/>'
      '</g></svg>';
}

const _eyes =
    '<circle cx="40" cy="54" r="5" fill="#1E2340"/><circle cx="60" cy="54" r="5" fill="#1E2340"/>'
    '<circle cx="41.5" cy="52.5" r="1.6" fill="#FFFFFF"/><circle cx="61.5" cy="52.5" r="1.6" fill="#FFFFFF"/>';
const _smile = '<path d="M44 66q6 5 12 0" stroke="#1E2340" stroke-width="3" fill="none" stroke-linecap="round"/>';

const Map<String, String> _heads = {
  'owl': '<path d="M27 38 31 18 42 32ZM73 38 69 18 58 32Z" fill="#5547C8"/><circle cx="50" cy="58" r="28" fill="#6C5CE7"/>'
      '<circle cx="40" cy="54" r="9" fill="#FFFFFF"/><circle cx="60" cy="54" r="9" fill="#FFFFFF"/>$_eyes<path d="M46 62h8l-4 7z" fill="#FFC23D"/>',
  'cat': '<path d="M26 44 28 18 46 34ZM74 44 72 18 54 34Z" fill="#F09A4A"/><path d="M30 38 31 25 40 33ZM70 38 69 25 60 33Z" fill="#FFC9A3"/>'
      '<circle cx="50" cy="58" r="27" fill="#F4A261"/>$_eyes<path d="M47 61h6l-3 4z" fill="#FF7A9A"/>$_smile'
      '<path d="M30 62h-9M30 67h-8M70 62h9M70 67h8" stroke="#1E2340" stroke-width="2" stroke-linecap="round"/>',
  'dog': '<circle cx="50" cy="58" r="27" fill="#D9A066"/><ellipse cx="25" cy="56" rx="9" ry="18" fill="#8B5A2B" transform="rotate(15 25 56)"/>'
      '<ellipse cx="75" cy="56" rx="9" ry="18" fill="#8B5A2B" transform="rotate(-15 75 56)"/><ellipse cx="50" cy="66" rx="13" ry="10" fill="#F3D3AE"/>'
      '$_eyes<ellipse cx="50" cy="61" rx="5" ry="3.5" fill="#1E2340"/><path d="M45 68q5 4 10 0" stroke="#1E2340" stroke-width="2.5" fill="none" stroke-linecap="round"/>',
  'fox': '<path d="M24 46 26 16 46 34ZM76 46 74 16 54 34Z" fill="#E8743B"/><path d="M29 40 30 25 40 34ZM71 40 70 25 60 34Z" fill="#FFFFFF"/>'
      '<circle cx="50" cy="58" r="27" fill="#E8743B"/><path d="M24 60q13 20 26 22 13-2 26-22q-13 6-26 6t-26-6z" fill="#FFFFFF"/>'
      '$_eyes<ellipse cx="50" cy="68" rx="4" ry="3" fill="#1E2340"/>',
  'bear': '<circle cx="29" cy="36" r="10" fill="#8D6E63"/><circle cx="71" cy="36" r="10" fill="#8D6E63"/><circle cx="29" cy="36" r="5" fill="#C9A28F"/>'
      '<circle cx="71" cy="36" r="5" fill="#C9A28F"/><circle cx="50" cy="58" r="27" fill="#A1887F"/><ellipse cx="50" cy="67" rx="12" ry="9" fill="#E3CBBE"/>'
      '$_eyes<ellipse cx="50" cy="63" rx="5" ry="3.5" fill="#1E2340"/>',
  'bunny': '<ellipse cx="39" cy="22" rx="7" ry="20" fill="#F1F1F6"/><ellipse cx="61" cy="22" rx="7" ry="20" fill="#F1F1F6"/>'
      '<ellipse cx="39" cy="24" rx="3.5" ry="14" fill="#FFB3C7"/><ellipse cx="61" cy="24" rx="3.5" ry="14" fill="#FFB3C7"/>'
      '<circle cx="50" cy="60" r="26" fill="#F1F1F6"/>$_eyes<path d="M47 62h6l-3 4z" fill="#FF7A9A"/>$_smile'
      '<circle cx="33" cy="64" r="4" fill="#FFB3C7" fill-opacity="0.8"/><circle cx="67" cy="64" r="4" fill="#FFB3C7" fill-opacity="0.8"/>',
  'panda': '<circle cx="29" cy="36" r="10" fill="#1E2340"/><circle cx="71" cy="36" r="10" fill="#1E2340"/><circle cx="50" cy="58" r="27" fill="#FFFFFF"/>'
      '<ellipse cx="39" cy="54" rx="8" ry="10" fill="#1E2340" transform="rotate(20 39 54)"/><ellipse cx="61" cy="54" rx="8" ry="10" fill="#1E2340" transform="rotate(-20 61 54)"/>'
      '<circle cx="40" cy="53" r="3" fill="#FFFFFF"/><circle cx="60" cy="53" r="3" fill="#FFFFFF"/><ellipse cx="50" cy="64" rx="4.5" ry="3" fill="#1E2340"/>$_smile',
  'frog': '<circle cx="36" cy="38" r="11" fill="#6CC24A"/><circle cx="64" cy="38" r="11" fill="#6CC24A"/><ellipse cx="50" cy="62" rx="29" ry="24" fill="#6CC24A"/>'
      '<circle cx="36" cy="38" r="7" fill="#FFFFFF"/><circle cx="64" cy="38" r="7" fill="#FFFFFF"/><circle cx="36" cy="39" r="4" fill="#1E2340"/>'
      '<circle cx="64" cy="39" r="4" fill="#1E2340"/><path d="M34 66q16 12 32 0" stroke="#1E2340" stroke-width="3" fill="none" stroke-linecap="round"/>'
      '<circle cx="30" cy="62" r="4" fill="#FF8FB1" fill-opacity="0.6"/><circle cx="70" cy="62" r="4" fill="#FF8FB1" fill-opacity="0.6"/>',
};

String headSvg(String animal, int color) =>
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><circle cx="50" cy="50" r="50" fill="${hexInt(color)}"/>'
    '<g transform="translate(50 52) scale(0.92) translate(-50 -56)">${_heads[animal] ?? _heads['owl']!}</g></svg>';

String stickerSvg(int table, bool earned, Color muted) {
  if (!earned) {
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
        '<circle cx="50" cy="50" r="42" fill="none" stroke="${hex(muted)}" stroke-opacity="0.5" stroke-width="5" stroke-dasharray="9 8"/>'
        '<text x="50" y="62" text-anchor="middle" font-size="32" font-weight="700" fill="${hex(muted)}" font-family="Fredoka">$table</text></svg>';
  }
  final pts = StringBuffer();
  for (var i = 0; i < 24; i++) {
    final r = i.isOdd ? 40 : 49;
    final a = math.pi * i / 12;
    pts.write('${(50 + r * math.sin(a)).toStringAsFixed(1)},${(50 - r * math.cos(a)).toStringAsFixed(1)} ');
  }
  return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
      '<polygon points="${pts.toString().trim()}" fill="${hex(C.table(table))}"/>'
      '<circle cx="50" cy="50" r="33" fill="#FFFFFF" fill-opacity="0.22"/>'
      '<path d="m50 14 4 8 9 1-6 6 1.5 9-8.5-4.5L41.5 38 43 29l-6-6 9-1z" fill="#FFC23D"/>'
      '<text x="50" y="76" text-anchor="middle" font-size="34" font-weight="700" fill="#FFFFFF" font-family="Fredoka">$table</text></svg>';
}

class Owl extends StatelessWidget {
  const Owl({super.key, this.mood = OwlMood.wait, this.size = 80});

  final OwlMood mood;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SvgPicture.string(owlSvg(mood), width: size * 1.12, height: size * 1.04),
      );
}

class AnimalHead extends StatelessWidget {
  const AnimalHead({super.key, required this.animal, required this.color, this.size = 48});

  final String animal;
  final int color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SvgPicture.string(headSvg(animal, color), width: size, height: size),
      );
}

class Sticker extends StatelessWidget {
  const Sticker({super.key, required this.table, required this.earned, this.size = 56});

  final int table;
  final bool earned;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SvgPicture.string(stickerSvg(table, earned, Pal.of(context).muted), width: size, height: size),
      );
}
