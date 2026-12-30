import 'package:material_ui/material_ui.dart';

import '../models/roof_material.dart';
import '../providers/app_state.dart';
import '../utils/unit_converter.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, this.state});

  final AppState? state;

  @override
  Widget build(BuildContext context) {
    final appState = state;
    final items = appState?.history ?? const [];
    final useMetric = appState?.useMetric ?? true;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Text(
            'History',
            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            items.isEmpty
                ? 'No saved estimates yet'
                : '${items.length} saved estimate${items.length == 1 ? '' : 's'}',
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          if (items.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.history_outlined, size: 42, color: colors.onSurfaceVariant),
                    const SizedBox(height: 12),
                    Text(
                      'Save a calculation from the Calculate tab to see it here.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      child: const Icon(Icons.water_drop_outlined),
                    ),
                    title: Text(
                      item.label,
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${RoofMaterial.fromId(item.roofMaterial).label} • '
                      '${UnitConverter.formatVolume(item.harvestedLiters, metric: useMetric)}\n'
                      'Tank: ${UnitConverter.formatVolume(item.recommendedTankLiters, metric: useMetric)}',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Delete estimate',
                      onPressed: appState == null
                          ? null
                          : () async {
                              await appState.removeCalculation(item.id);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Removed ${item.label}'),
                                  action: SnackBarAction(
                                    label: 'Undo',
                                    onPressed: () => appState.addCalculation(item),
                                  ),
                                ),
                              );
                            },
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
