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

  @override
  Widget build(BuildContext context) {
    final color = formatColor(format);
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(formatIcon(format), size: 40, color: color),
              const SizedBox(height: 10),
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
      ),
    );
  }
}
