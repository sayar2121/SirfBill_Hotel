import 'package:material_ui/material_ui.dart';

class BuildingErrorState extends StatelessWidget {
  final String errorMessage;
  final Color cardBg;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onRetry;
  final VoidCallback onCreate;

  const BuildingErrorState({
    super.key,
    required this.errorMessage,
    required this.cardBg,
    required this.textPrimary,
    required this.textSecondary,
    required this.onRetry,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDC2626).withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 36, color: Color(0xFFDC2626)),
          const SizedBox(height: 10),
          Text('Could not load buildings', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: textPrimary)),
          const SizedBox(height: 4),
          Text(errorMessage, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: textSecondary)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            children: [
              OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Retry')),
              ElevatedButton.icon(
                onPressed: onCreate,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Add Building'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BuildingEmptyState extends StatelessWidget {
  final bool hasAnyBuildings;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const BuildingEmptyState({
    super.key,
    required this.hasAnyBuildings,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(36),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        children: [
          Icon(Icons.domain_disabled_rounded, size: 40, color: textSecondary),
          const SizedBox(height: 10),
          Text(
            !hasAnyBuildings ? 'No buildings added yet' : 'No buildings match your filter',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: textPrimary),
          ),
          const SizedBox(height: 4),
          Text('Click "Add Building" to create a building and generate role credentials.', style: TextStyle(fontSize: 12.5, color: textSecondary)),
        ],
      ),
    );
  }
}
