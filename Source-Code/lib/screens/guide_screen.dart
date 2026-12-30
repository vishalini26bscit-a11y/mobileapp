import 'package:material_ui/material_ui.dart';

import '../models/roof_material.dart';
import '../providers/app_state.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key, this.state});

  final AppState? state;

  @override
  Widget build(BuildContext context) {
    final appState = state;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final themeMode = appState?.themeMode ?? ThemeMode.system;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Text(
            'Guide',
            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Offline harvesting reference & display settings',
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Appearance', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment<ThemeMode>(value: ThemeMode.system, label: Text('System')),
                      ButtonSegment<ThemeMode>(value: ThemeMode.light, label: Text('Light')),
                      ButtonSegment<ThemeMode>(value: ThemeMode.dark, label: Text('Dark')),
                    ],
                    selected: <ThemeMode>{themeMode},
                    onSelectionChanged: (selection) => appState?.setThemeMode(selection.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Runoff Coefficients', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  for (final material in RoofMaterial.values)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(material.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(material.description),
                      trailing: Text(
                        material.runoffCoefficient.toStringAsFixed(2),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Maintenance Tips', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const Text('• Clean gutters and leaf guards before each monsoon season.'),
                  const SizedBox(height: 6),
                  const Text('• Flush first-flush diverters after dry spells.'),
                  const SizedBox(height: 6),
                  const Text('• Keep tank inlets screened to prevent mosquito breeding.'),
                  const SizedBox(height: 6),
                  const Text('• Inspect overflow pipes and tank seals annually.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
