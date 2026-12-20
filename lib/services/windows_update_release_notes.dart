part of 'windows_auto_updater.dart';

List<_ReleaseHighlight> _parseReleaseNotes(String rawNotes) {
  if (rawNotes.isEmpty || rawNotes.contains('compare/')) {
    return [
      _ReleaseHighlight(
        category: 'PERFORMANCE & CACHING',
        title: 'Debounced Image Loading & Persistent Cache',
        description:
            'Throttled 10-concurrency image queue with RAM & disk caching for instant, stutter-free POS Menu & Billing.',
        icon: Icons.speed_rounded,
        color: const Color(0xFF10B981),
      ),
      _ReleaseHighlight(
        category: 'POS LAYOUT',
        title: 'Fixed Top & Bottom Billing Controls',
        description:
            'Fixed header with horizontal table carousel, customer bar, and anchored bottom financial summary for smooth cart scrolling.',
        icon: Icons.table_restaurant_rounded,
        color: const Color(0xFF2563EB),
      ),
      _ReleaseHighlight(
        category: 'SCROLLING & ACCESSIBILITY',
        title: 'Full Horizontal & Vertical Scrollbars',
        description:
            'Interactive visible scrollbars added across food items, categories, and order lists for effortless mouse & touch control.',
        icon: Icons.swap_horiz_rounded,
        color: const Color(0xFF7C3AED),
      ),
      _ReleaseHighlight(
        category: 'CODEBASE OPTIMIZATION',
        title: 'Streamlined Codebase & Dead Code Purge',
        description:
            'Removed legacy medical/lab files and replaced verbose network image builders with lightweight cached providers.',
        icon: Icons.cleaning_services_rounded,
        color: const Color(0xFFEA580C),
      ),
    ];
  }

  final lines = rawNotes.split('\n');
  final List<_ReleaseHighlight> items = [];

  for (var line in lines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;

    String text = trimmed.replaceAll(RegExp(r'^[\*\-\•]\s*'), '').trim();
    if (text.isEmpty) continue;

    IconData icon = Icons.check_circle_outline_rounded;
    Color color = const Color(0xFF166534);
    String category = 'IMPROVEMENT';

    final lower = text.toLowerCase();
    if (lower.contains('fix') ||
        lower.contains('bug') ||
        lower.contains('resolve')) {
      icon = Icons.bug_report_outlined;
      color = const Color(0xFFDC2626);
      category = 'BUG FIX';
    } else if (lower.contains('feat') ||
        lower.contains('new') ||
        lower.contains('add')) {
      icon = Icons.new_releases_outlined;
      color = const Color(0xFF2563EB);
      category = 'NEW FEATURE';
    } else if (lower.contains('speed') ||
        lower.contains('fast') ||
        lower.contains('perf')) {
      icon = Icons.speed_rounded;
      color = const Color(0xFFD97706);
      category = 'PERFORMANCE';
    }

    items.add(
      _ReleaseHighlight(
        category: category,
        title: text,
        description: '',
        icon: icon,
        color: color,
      ),
    );
  }

  if (items.isEmpty) {
    return [
      _ReleaseHighlight(
        category: 'ENHANCEMENT',
        title: 'General performance improvements and stability fixes',
        description: 'Contains key optimizations for daily operations.',
        icon: Icons.check_circle_outline_rounded,
        color: const Color(0xFF166534),
      )
    ];
  }

  return items;
}

class _ReleaseHighlight {
  final String category;
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  _ReleaseHighlight({
    required this.category,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}
