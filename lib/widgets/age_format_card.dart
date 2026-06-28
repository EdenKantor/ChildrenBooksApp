import 'package:flutter/material.dart';

import '../utils/format_visuals.dart';

/// One tappable card on the Home grid: an age group in a specific format.
class AgeFormatCard extends StatelessWidget {
  final String ageGroup;
  final String format;
  final VoidCallback onTap;

  const AgeFormatCard({
    super.key,
    required this.ageGroup,
    required this.format,
    required this.onTap,
  });

  /// Age image path: ageGroup `0-4` -> `assets/ages/ages_0_4.png`.
  String _ageImage() => 'assets/ages/ages_${ageGroup.replaceAll('-', '_')}.png';

  @override
  Widget build(BuildContext context) {
    final color = formatColor(format);
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Image.asset(
                    _ageImage(),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: color.withValues(alpha: 0.12),
                      alignment: Alignment.center,
                      child: Icon(formatIcon(format), size: 36, color: color),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Ages $ageGroup',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatLabel(format),
                    style: TextStyle(color: color, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
