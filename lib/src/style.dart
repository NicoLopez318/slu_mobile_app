import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'api.dart';
import 'avatar_url.dart';

const navy = Color(0xFF0B101F);
const panel = Color(0xFF070E1E);
const border = Color(0xFF283044);
const muted = Color(0xFFAAB2C4);
const orange = Color(0xFFFF6A00);
const blue = Color(0xFF0788FF);
const linkBlue = Color(0xFF75B8FF);
const purple = Color(0xFF202A3B);
const green = Color(0xFF00C527);

String initialsForName(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  final selected = parts.length == 1
      ? [parts.first]
      : [parts.first, parts.last];
  return selected
      .map((part) => String.fromCharCode(part.runes.first).toUpperCase())
      .join();
}

final appTheme = ThemeData(
  fontFamily: 'Poppins',
  brightness: Brightness.dark,
  useMaterial3: true,
  scaffoldBackgroundColor: navy,
  colorScheme: const ColorScheme.dark(
    primary: orange,
    secondary: orange,
    surface: panel,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
  ),
  textTheme: const TextTheme(
    bodyMedium: TextStyle(fontSize: 14, letterSpacing: 0),
    bodySmall: TextStyle(fontSize: 12, letterSpacing: 0),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFF141026),
    hintStyle: const TextStyle(color: muted, fontSize: 14),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: orange),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: orange,
      foregroundColor: Colors.white,
      minimumSize: const Size(48, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      textStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      side: const BorderSide(color: orange),
      minimumSize: const Size(48, 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
  dividerTheme: const DividerThemeData(color: Color(0xFF272A39)),
);

class UiArt extends StatelessWidget {
  const UiArt(
    this.name, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });
  final String name;
  final double? width, height;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) {
    final sourceSize = _ArtworkOutline.sourceSizes[name];
    const transparentArt = {
      'star',
      'level-one',
      'level-two',
      'level-three',
      'earned-badge',
      'organization-badge',
      'rank-one',
      'rank-two',
      'rank-three',
    };
    if (transparentArt.contains(name)) {
      return SizedBox(
        width: width,
        height: height,
        child: FittedBox(
          fit: fit,
          child: SizedBox(
            width: sourceSize!.width,
            height: sourceSize.height,
            child: Image.asset(
              'assets/ui/$name-transparent.png',
              fit: BoxFit.fill,
              cacheWidth: 384,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      );
    }
    if (sourceSize == null) {
      return Image.asset(
        'assets/ui/$name.png',
        width: width,
        height: height,
        fit: fit,
        filterQuality: FilterQuality.high,
      );
    }
    // Clip only the outside silhouette. Keep the supplied artwork unchanged.
    return SizedBox(
      width: width,
      height: height,
      child: FittedBox(
        fit: fit,
        child: SizedBox(
          width: sourceSize.width,
          height: sourceSize.height,
          child: ClipPath(
            clipper: _ArtworkOutline(name),
            child: Image.asset(
              'assets/ui/$name.png',
              fit: BoxFit.fill,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      ),
    );
  }
}

class _ArtworkOutline extends CustomClipper<Path> {
  const _ArtworkOutline(this.name);
  final String name;
  static const sourceSizes = <String, Size>{
    'star': Size(43, 43),
    'earned-badge': Size(37, 44),
    'organization-badge': Size(38, 44),
    'badge-leadership': Size(93, 107),
    'badge-community': Size(94, 107),
    'badge-mentor': Size(94, 107),
    'badge-participant': Size(94, 109),
    'badge-streak': Size(93, 109),
    'badge-team': Size(93, 107),
    'level-one': Size(77, 66),
    'level-two': Size(77, 72),
    'level-three': Size(77, 74),
    'level-four': Size(77, 72),
    'rank-one': Size(32, 40),
    'rank-two': Size(32, 40),
    'rank-three': Size(32, 40),
    'podium-first': Size(96, 129),
    'podium-second': Size(81, 100),
    'podium-third': Size(60, 84),
  };
  Path polygon(Size size, List<Offset> points) => Path()
    ..addPolygon(
      points.map((p) => Offset(p.dx * size.width, p.dy * size.height)).toList(),
      true,
    );
  @override
  Path getClip(Size size) {
    if (name.startsWith('podium-')) {
      final circleHeight = name == 'podium-second'
          ? .81
          : name == 'podium-third'
          ? .71
          : .75;
      final circle = Path()
        ..addOval(Rect.fromLTWH(0, 0, size.width, size.height * circleHeight));
      final shield = polygon(size, const [
        Offset(.23, .51),
        Offset(.5, .44),
        Offset(.79, .53),
        Offset(.81, .77),
        Offset(.68, .93),
        Offset(.5, .98),
        Offset(.29, .92),
        Offset(.19, .75),
      ]);
      return Path.combine(PathOperation.union, circle, shield);
    }
    if (name.startsWith('rank-')) {
      return polygon(size, const [
        Offset(.5, .035),
        Offset(.86, .20),
        Offset(.86, .67),
        Offset(.77, .81),
        Offset(.5, .94),
        Offset(.23, .81),
        Offset(.14, .67),
        Offset(.14, .20),
      ]);
    }
    if (name.startsWith('badge-')) {
      return polygon(size, const [
        Offset(.5, .01),
        Offset(.99, .23),
        Offset(.99, .74),
        Offset(.5, 1),
        Offset(.01, .74),
        Offset(.01, .23),
      ]);
    }
    if (name.endsWith('-badge')) {
      return polygon(size, const [
        Offset(.5, .045),
        Offset(.91, .24),
        Offset(.91, .72),
        Offset(.5, .96),
        Offset(.09, .72),
        Offset(.09, .24),
      ]);
    }
    if (name == 'star') {
      return polygon(size, const [
        Offset(.5, .025),
        Offset(.66, .30),
        Offset(.96, .34),
        Offset(.76, .57),
        Offset(.80, .91),
        Offset(.50, .77),
        Offset(.20, .91),
        Offset(.24, .57),
        Offset(.04, .34),
        Offset(.34, .30),
      ]);
    }
    if (name == 'level-four') return Path()..addOval(Offset.zero & size);
    return polygon(size, const [
      Offset(.49, .02),
      Offset(.81, .11),
      Offset(.81, .27),
      Offset(.87, .22),
      Offset(.93, .33),
      Offset(.96, .47),
      Offset(.90, .68),
      Offset(.77, .82),
      Offset(.60, .92),
      Offset(.49, .94),
      Offset(.31, .87),
      Offset(.15, .74),
      Offset(.055, .54),
      Offset(.06, .34),
      Offset(.14, .23),
      Offset(.20, .31),
      Offset(.19, .11),
    ]);
  }

  @override
  bool shouldReclip(_ArtworkOutline oldClipper) => oldClipper.name != name;
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 25,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
      color: panel,
    ),
    child: child,
  );
}

class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    this.name = '',
    this.size = 44,
    this.organization = false,
    this.imageUrl,
  });
  final String name;
  final double size;
  final bool organization;
  final String? imageUrl;
  String get artwork {
    if (organization) {
      if (name.toLowerCase().contains('funtime')) return 'funtime';
      if (name.startsWith('Community')) return 'org-two';
      if (name.startsWith('Scholar')) return 'org-three';
      if (name.startsWith('Outreach')) return 'org-four';
      return 'org-five';
    }
    if (name.startsWith('May Mayers')) return 'may';
    if (name.startsWith('Jojo') || name.startsWith('Mayla')) return 'jojo';
    if (name.startsWith('Bruno')) return 'bruno';
    if (name.startsWith('Brinson')) return 'brinson';
    if (name.startsWith('Juan')) return 'org-one';
    if (name.startsWith('Handy')) return 'org-two';
    if (name.startsWith('Jungtaek')) return 'jungtaek';
    return 'franco';
  }

  @override
  Widget build(BuildContext context) {
    final url = organization ? null : resolveAvatarUrl(imageUrl, apiBaseUrl);
    final fallback = organization
        ? UiArt(artwork, width: size, height: size, fit: BoxFit.cover)
        : Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            color: const Color(0xFF26344A),
            child: Text(
              initialsForName(name),
              style: TextStyle(
                color: Colors.white,
                fontSize: size * .36,
                fontWeight: FontWeight.w700,
              ),
            ),
          );
    return ClipOval(
      child: url == null || url.isEmpty || organization
          ? fallback
          : Image.network(
              url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
                  wasSynchronouslyLoaded || frame != null ? child : fallback,
              errorBuilder: (context, error, stackTrace) => fallback,
            ),
    );
  }
}

class Medal extends StatelessWidget {
  const Medal({
    super.key,
    required this.icon,
    this.color = const Color(0xFFAF7BFF),
    this.size = 58,
  });
  final IconData icon;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) {
    final art = switch (icon) {
      Icons.star_rounded => 'star',
      Icons.workspace_premium || Icons.emoji_events_outlined => 'level-three',
      Icons.volunteer_activism => 'badge-community',
      Icons.local_fire_department => 'badge-streak',
      Icons.emoji_events => 'badge-participant',
      Icons.groups => 'badge-team',
      Icons.shield_outlined => 'organization-badge',
      _ => 'earned-badge',
    };
    return UiArt(art, width: size, height: size);
  }
}

void notice(BuildContext context, String message) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action, this.onTap});
  final String text;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 3,
      children: [
        Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        if (action != null)
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(40, 32),
            ),
            child: Text(
              action!,
              style: const TextStyle(color: orange, fontSize: 12),
            ),
          ),
      ],
    ),
  );
}

class LabeledField extends StatelessWidget {
  const LabeledField(
    this.label, {
    super.key,
    required this.controller,
    this.hint,
    this.lines = 1,
    this.number = false,
    this.required = true,
    this.uppercase = false,
    this.maxLength,
  });
  final String label;
  final TextEditingController controller;
  final String? hint;
  final int lines;
  final bool number, required;
  final bool uppercase;
  final int? maxLength;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (required)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(
                  text: ' *',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          )
        else
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: lines,
          maxLength: maxLength,
          inputFormatters: uppercase ? const [UppercaseTextFormatter()] : null,
          textCapitalization: uppercase
              ? TextCapitalization.characters
              : TextCapitalization.sentences,
          style: const TextStyle(fontSize: 14, height: 1.3),
          keyboardType: number ? TextInputType.number : null,
          decoration: InputDecoration(
            hintText: hint ?? 'Enter ${label.toLowerCase()}',
            isDense: true,
          ),
          validator: (value) {
            if (required && (value == null || value.trim().isEmpty)) {
              return '$label is required';
            }
            if (number &&
                (int.tryParse(value ?? '') == null || int.parse(value!) <= 0)) {
              return 'Enter a number greater than zero';
            }
            return null;
          },
        ),
      ],
    ),
  );
}

class UppercaseTextFormatter extends TextInputFormatter {
  const UppercaseTextFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed) return newValue;
    final uppercase = newValue.text.toUpperCase();
    if (uppercase == newValue.text) return newValue;
    int capitalizedOffset(int offset) => offset < 0
        ? offset
        : newValue.text.substring(0, offset).toUpperCase().length;
    return newValue.copyWith(
      text: uppercase,
      selection: newValue.selection.copyWith(
        baseOffset: capitalizedOffset(newValue.selection.baseOffset),
        extentOffset: capitalizedOffset(newValue.selection.extentOffset),
      ),
    );
  }
}

String displayedStatus(String value) => switch (value) {
  'All statuses' => 'All Statuses',
  'Under review' => 'Under Review',
  'Needs revision' => 'Need Revision',
  _ => value,
};
Color statusColor(String value) => switch (value) {
  'Approved' || 'Registered' || 'Open' => green,
  'Needs revision' || 'Pending' => const Color(0xFFFFC34C),
  'Declined' => const Color(0xFFFF2424),
  'Draft' => muted,
  _ => blue,
};

class StatusChip extends StatelessWidget {
  const StatusChip(this.value, {super.key});
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: statusColor(value).withValues(alpha: .09),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      displayedStatus(value),
      style: TextStyle(
        color: statusColor(value),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

class LevelEmblem extends StatelessWidget {
  const LevelEmblem({super.key, required this.level, this.size = 48});
  final int level;
  final double size;
  @override
  Widget build(BuildContext context) => UiArt(
    ['level-one', 'level-two', 'level-three', 'level-four'][level - 1],
    width: size,
    height: size,
  );
}
