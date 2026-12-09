import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Line icons, 24 x 24, drawn with the current stroke colour.
const Map<String, String> kIconPaths = {
  'sun': '<circle cx="12" cy="12" r="3.6"/><path d="M12 3.2v2.3M12 18.500v2.300M3.2 12h2.300M18.5 12h2.300M5.8 5.800l1.6 1.600M16.6 16.600l1.6 1.600M5.8 18.200l1.6-1.600M16.6 7.400l1.6-1.6"/>',
  'book': '<path d="M3.5 5.500c2.8-1 5.7-.8 8.5.9 2.8-1.7 5.7-1.9 8.5-.9v12.600c-2.8-1-5.7-.8-8.5.9-2.8-1.7-5.7-1.9-8.5-.9zM12 6.400V19"/>',
  'drop': '<path d="M12 3.500c3.3 4 5.6 6.9 5.6 9.900a5.6 5.6 0 0 1-11.2 0c0-3 2.3-5.9 5.6-9.900z"/>',
  'leaf': '<path d="M5 19.500C4.5 11 9.5 5.5 19.5 4.500c.5 9.5-4.5 15-13 14.500zM5 19.500c2.8-4.2 5.8-7.2 9.5-9.5"/>',
  'pen': '<path d="M4 20l1.2-4.300L16.4 4.500a2.2 2.2 0 0 1 3.1 3.100L8.3 18.800zM14.3 6.600l3.1 3.1"/>',
  'moon': '<path d="M19.5 14.300A8 8 0 0 1 9.7 4.500a7.8 7.8 0 1 0 9.8 9.800z"/>',
  'heart': '<path d="M12 20s-7.5-4.6-7.5-10.200A4.3 4.3 0 0 1 12 7.200a4.3 4.3 0 0 1 7.5 2.600C19.5 15.4 12 20 12 20z"/>',
  'apple': '<path d="M12 7.300c-2.2-1.5-6.3-.9-6.3 4.3 0 4 2.5 8 4.6 8 .8 0 1.1-.5 1.7-.5s.9.5 1.7.5c2.1 0 4.6-4 4.6-8 0-5.2-4.1-5.8-6.3-4.300zM12 7.300c0-2 .9-3.2 2.6-3.8"/>',
  'lotus': '<path d="M12 19.500c-3.2 0-8.2-1.5-8.2-6.3 2 0 4 .6 5.2 2.1-.9-3.2.2-7.1 3-10.3 2.8 3.2 3.9 7.1 3 10.3 1.2-1.5 3.2-2.1 5.2-2.1 0 4.8-5 6.3-8.2 6.300z"/>',
  'smile': '<circle cx="12" cy="12" r="8.5"/><path d="M8.6 14.200a4 4 0 0 0 6.8 0M9.2 9.800v.4M14.8 9.800v.4"/>',
  'spark': '<path d="M12 3.500l1.9 5.6 5.6 1.9-5.6 1.900L12 18.500l-1.9-5.600L4.5 11l5.6-1.900z"/>',
  'dumbbell': '<path d="M4 9.500v5M7 7.500v9M17 7.500v9M20 9.500v5M7 12h10"/>',
  'check': '<path d="M5 12.600l4.6 4.600L19 7.6"/>',
  'plus': '<path d="M12 5v14M5 12h14"/>',
  'x': '<path d="M6 6l12 12M18 6L6 18"/>',
  'sliders': '<path d="M4 7.500h9M17.5 7.500H20M4 16.500h2.500M11 16.500h9"/><circle cx="15.3" cy="7.5" r="2.2"/><circle cx="8.7" cy="16.5" r="2.2"/>',
  'gear': '<circle cx="12" cy="12" r="3"/><path d="M12 3.500v2.200M12 18.300v2.200M3.5 12h2.200M18.3 12h2.200M6 6l1.6 1.600M16.4 16.400L18 18M6 18l1.6-1.600M16.4 7.600L18 6"/>',
  'back': '<path d="M14.5 5.500L8 12l6.5 6.5"/>',
  'fwd': '<path d="M9.5 5.500L16 12l-6.5 6.5"/>',
  'down': '<path d="M5.5 9.500L12 16l6.5-6.5"/>',
  'share': '<path d="M12 14.500V3.800M8 7.500l4-3.9 4 3.900M5.5 11.500v6.300a2 2 0 0 0 2 2h9a2 2 0 0 0 2-2v-6.3"/>',
  'bell': '<path d="M6.2 16.500V11a5.8 5.8 0 0 1 11.6 0v5.500l1.5 2H4.700zM10 20.500a2.1 2.1 0 0 0 4 0"/>',
  'cal': '<rect x="4" y="5.5" width="16" height="14.5" rx="3"/><path d="M4 10.500h16M8.5 3.500v4M15.5 3.500v4"/>',
  'flame': '<path d="M12 3.500c.6 3.2 5.2 5 5.2 10.200a5.2 5.2 0 0 1-10.4 0c0-1.9.9-3.2 2-4.3.2 1.8.9 2.8 2 3.1-.4-3 .1-5.9 1.2-9z"/>',
  'chart': '<path d="M5.5 19.500V11M12 19.500v-15M18.5 19.500v-6"/>',
  'ring': '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3.5"/>',
  'list': '<path d="M9 6.500h11M9 12h11M9 17.500h11M4.5 6.500h.2M4.5 12h.2M4.5 17.500h.2"/>',
  'dots': '<path d="M6 12h.2M12 12h.2M18 12h.2"/>',
  'edit': '<path d="M4 20h16M6 16l1-3.8 9-9a2 2 0 0 1 2.8 2.800l-9 9z"/>',
  'home': '<path d="M4.5 11L12 4.500l7.5 6.500v8a1 1 0 0 1-1 1h-4.300v-5.500H9.800V20H5.500a1 1 0 0 1-1-1z"/>',
  'lock': '<rect x="5.5" y="10.5" width="13" height="9.5" rx="2.5"/><path d="M8.5 10.500V8a3.5 3.5 0 0 1 7 0v2.5"/>',
  'archive': '<rect x="3.5" y="5" width="17" height="4.5" rx="1.5"/><path d="M5.5 9.500v8a2 2 0 0 0 2 2h9a2 2 0 0 0 2-2v-8M10 13.500h4"/>',
  'import': '<path d="M12 3.800v10.700M8 10.800l4 3.900 4-3.900M5.500 11.500v6.300a2 2 0 0 0 2 2h9a2 2 0 0 0 2-2v-6.3"/>',
  'shield': '<path d="M12 3.500l7 2.500v5.500c0 4.300-2.800 7.500-7 9-4.200-1.500-7-4.700-7-9V6z"/><path d="M9 12l2.200 2.200L15 10.300"/>',
  'star': '<path d="M12 4l2.4 5 5.4.7-4 3.8 1 5.4-4.8-2.6-4.8 2.6 1-5.4-4-3.8 5.4-.7z"/>',
  'image': '<rect x="4" y="5" width="16" height="14" rx="3"/><path d="M4.5 16l4.5-4.5 4 4 2.5-2.5 4 4"/><circle cx="15.5" cy="9.5" r="1.3"/>',
  'print': '<path d="M7.5 9V4.500h9V9M7.5 16.500h-2a1.5 1.5 0 0 1-1.5-1.500v-4.500A1.5 1.5 0 0 1 5.5 9h13a1.5 1.5 0 0 1 1.5 1.500V15a1.5 1.5 0 0 1-1.5 1.500h-2M7.5 13.500h9v6h-9z"/>',
  'clock': '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.500V12l3 2"/>',
  'repeat': '<path d="M5 10.500V9a3 3 0 0 1 3-3h10.500M16 3.500L18.5 6 16 8.500M19 13.500V15a3 3 0 0 1-3 3H5.500M8 20.500L5.5 18 8 15.5"/>',
  'grid': '<rect x="4.5" y="4.5" width="6" height="6" rx="1.5"/><rect x="13.5" y="4.5" width="6" height="6" rx="1.5"/><rect x="4.5" y="13.5" width="6" height="6" rx="1.5"/><rect x="13.5" y="13.5" width="6" height="6" rx="1.5"/>',
  'user': '<circle cx="12" cy="8.5" r="3.7"/><path d="M4.8 20c.8-3.6 3.7-5.3 7.2-5.300s6.4 1.7 7.2 5.3"/>',
  'palette': '<path d="M12 4a8 8 0 1 0 0 16c1.4 0 1.9-1 1.5-2-.5-1.3.3-2.5 1.7-2.500H17a3 3 0 0 0 3-3C20 7.6 16.4 4 12 4z"/><path d="M8 11.500h.2M10.5 8h.2M14.5 8h.2"/>',
  'run': '<circle cx="14.5" cy="5" r="1.8"/><path d="M8 11.5l3.5-3 3.2 2.2 2.8.3M11.5 8.500l-1 5 3.5 2.500v4.500M10 14.500L7.5 17 4.5 17"/>',
  'bike': '<circle cx="6" cy="16" r="3.5"/><circle cx="18" cy="16" r="3.5"/><path d="M6 16l4-7h5l3 7M10 9l-1-2.500H7M12.5 16L15 9"/>',
  'cup': '<path d="M5 9h11v5.500a4.5 4.5 0 0 1-4.5 4.500h-2A4.5 4.5 0 0 1 5 14.500zM16 10.500h1.500a2.5 2.5 0 0 1 0 5H16M8 3.500v2.500M11.5 3.500v2.5"/>',
  'music': '<path d="M9 17.500V5.500l10-2v12"/><circle cx="6.5" cy="17.5" r="2.5"/><circle cx="16.5" cy="15.5" r="2.5"/>',
  'brush': '<path d="M14.5 4.500l5 5-8 8-5-5zM6.5 12.500l-2 2c-1.5 1.5-.5 3.5-2 5 3 .5 5.5-.5 7-2l2-2"/>',
  'phone': '<rect x="7" y="3" width="10" height="18" rx="2.5"/><path d="M10.5 6h3M5 5l14 14"/>',
  'tooth': '<path d="M7.5 4.500c2 0 2.5 1 4.5 1s2.5-1 4.5-1c2.5 0 3.5 2.5 3 5-.5 2.5-1.5 3.5-2 6-.3 1.8-.5 4-1.8 4-1.7 0-1-4.5-3.7-4.500S10 19.5 8.3 19.500c-1.3 0-1.5-2.2-1.8-4-.5-2.5-1.5-3.5-2-6-.5-2.5.5-5 3-5z"/>',
  'pill': '<rect x="3.5" y="8.5" width="17" height="7" rx="3.5" transform="rotate(-35 12 12)"/><path d="M9.2 7.800l5.6 8.4"/>',
  'coin': '<circle cx="12" cy="12" r="8.5"/><path d="M14.5 9.300c-.5-1-1.4-1.5-2.5-1.5-1.5 0-2.5.8-2.5 2s1 1.8 2.5 2.2 2.5 1 2.5 2.2-1 2-2.5 2c-1.2 0-2.1-.5-2.6-1.500M12 6.300v1.500M12 16.200v1.5"/>',
  'broom': '<path d="M19.5 4.500l-8 8M8.5 10.500l5 5-2.5 4.500H5.500l-1.5-1.500v-5.500z"/>',
  'plant': '<path d="M12 20v-8M12 12c0-3.5-2.5-5.5-6.5-5.5 0 3.5 2.5 5.5 6.5 5.500zM12 14.500c0-3 2.2-4.8 6-4.8 0 3-2.2 4.8-6 4.800zM8 20h8"/>',
  'bed': '<path d="M3.5 18.500V6M3.5 15.500h17v3M20.5 15.500v-3a3 3 0 0 0-3-3h-7v6"/><circle cx="7" cy="11.5" r="1.8"/>',
};

/// Icons a habit can have, in the order of the picker.
const List<String> kHabitIcons = [
  'sun', 'moon', 'book', 'drop', 'leaf', 'heart', 'dumbbell', 'lotus', 'run', 'pen', 'apple', 'bed',
  'spark', 'smile', 'cup', 'music', 'brush', 'bike', 'phone', 'tooth', 'pill', 'coin', 'broom', 'plant',
];

class PixiIcon extends StatelessWidget {
  const PixiIcon(this.name, {super.key, this.size = 22, this.color = const Color(0xFF2A2521), this.stroke = 1.8});

  final String name;
  final double size;
  final Color color;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final hex = '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="$hex" '
        'stroke-opacity="${color.a.toStringAsFixed(3)}" stroke-width="$stroke" stroke-linecap="round" stroke-linejoin="round">'
        '${kIconPaths[name] ?? kIconPaths['spark']}</svg>';
    return SvgPicture.string(svg, width: size, height: size);
  }
}
