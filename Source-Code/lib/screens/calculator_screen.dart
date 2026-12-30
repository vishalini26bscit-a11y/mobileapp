import 'package:material_ui/material_ui.dart';

import '../models/roof_material.dart';
import '../providers/app_state.dart';
import '../services/calculation_service.dart';
import '../utils/unit_converter.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key, this.state});

  final AppState? state;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController(text: 'Main House');
  final _areaController = TextEditingController(text: '100');
  final _rainfallController = TextEditingController(text: '800');

  RoofMaterial _material = RoofMaterial.metal;

  bool get _useMetric => widget.state?.useMetric ?? true;

  @override
  void dispose() {
    _labelController.dispose();
    _areaController.dispose();
    _rainfallController.dispose();
    super.dispose();
  }

  double get _roofAreaSqM {
    final raw = double.tryParse(_areaController.text.trim()) ?? 0;
    return _useMetric ? raw : UnitConverter.sqFtToSqM(raw);
  }

  double get _rainfallMm {
    final raw = double.tryParse(_rainfallController.text.trim()) ?? 0;
    return _useMetric ? raw : UnitConverter.inchesToMm(raw);
  }

  double get _harvestedLiters => CalculationService.calculateHarvestedLiters(
        roofAreaSqM: _roofAreaSqM,
        rainfallMm: _rainfallMm,
        runoffCoefficient: _material.runoffCoefficient,
      );

  double get _recommendedTankLiters =>
      CalculationService.recommendTankLiters(_harvestedLiters);

  Future<void> _saveEstimate() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final calc = CalculationService.buildCalculation(
      label: _labelController.text,
      roofAreaSqM: _roofAreaSqM,
      rainfallMm: _rainfallMm,
      material: _material,
    );
    await widget.state?.addCalculation(calc);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved estimate: ${calc.label}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Text(
              'Calculator',
              style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Estimate roof rainwater harvest & tank size',
              style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment<bool>(value: true, label: Text('Metric (m², mm)')),
                ButtonSegment<bool>(value: false, label: Text('Imperial (ft², in)')),
              ],
              selected: <bool>{_useMetric},
              onSelectionChanged: (selection) {
                final metric = selection.first;
                widget.state?.setUseMetric(metric);
                setState(() {});
              },
            ),
            const SizedBox(height: 16),
            Card(
              color: colors.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ESTIMATED YIELD',
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onPrimaryContainer.withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      UnitConverter.formatVolume(_harvestedLiters, metric: _useMetric),
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Recommended tank: ${UnitConverter.formatVolume(_recommendedTankLiters, metric: _useMetric)}',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Estimate label',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _areaController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: _useMetric ? 'Roof catchment area (m²)' : 'Roof catchment area (ft²)',
                border: const OutlineInputBorder(),
              ),
              validator: (v) {
                final parsed = double.tryParse(v?.trim() ?? '');
                if (parsed == null || parsed <= 0) return 'Enter a positive area';
                return null;
              },
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _rainfallController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: _useMetric ? 'Annual rainfall (mm)' : 'Annual rainfall (in)',
                border: const OutlineInputBorder(),
              ),
              validator: (v) {
                final parsed = double.tryParse(v?.trim() ?? '');
                if (parsed == null || parsed <= 0) return 'Enter a positive rainfall depth';
                return null;
              },
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<RoofMaterial>(
              initialValue: _material,
              decoration: const InputDecoration(
                labelText: 'Roof material',
                border: OutlineInputBorder(),
              ),
              items: RoofMaterial.values
                  .map(
                    (m) => DropdownMenuItem<RoofMaterial>(
                      value: m,
                      child: Text('${m.label} (${m.runoffCoefficient.toStringAsFixed(2)})'),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _material = value);
              },
            ),
            const SizedBox(height: 6),
            Text(
              _material.description,
              style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saveEstimate,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save estimate'),
            ),
          ],
        ),
      ),
    );
  }
}
