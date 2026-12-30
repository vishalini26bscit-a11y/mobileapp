import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../utils/unit_converter.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onCalculate, this.state});

  final VoidCallback onCalculate;
  final AppState? state;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final latest = state?.latest;
    final totalSaved = state?.history.length ?? 0;
    final useMetric = state?.useMetric ?? true;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Text('RainWater', style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Collection planner', style: textTheme.titleMedium?.copyWith(color: colors.onSurfaceVariant)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [colors.primary, colors.tertiary]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('READY TO PLAN?', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const Text('Estimate your rainwater potential', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onCalculate,
                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: colors.primary),
                  icon: const Icon(Icons.calculate),
                  label: const Text('Start calculation'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Latest estimate', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  if (latest == null)
                    Text(
                      'No calculations saved yet. Tap "Start calculation" to begin.',
                      style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    )
                  else ...[
                    Text(
                      '${latest.label} — ${UnitConverter.formatVolume(latest.harvestedLiters, metric: useMetric)}',
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Recommended tank: ${UnitConverter.formatVolume(latest.recommendedTankLiters, metric: useMetric)}',
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.bookmark_outline, color: colors.primary),
              title: const Text('Saved estimates'),
              trailing: Text(
                '$totalSaved',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: colors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
