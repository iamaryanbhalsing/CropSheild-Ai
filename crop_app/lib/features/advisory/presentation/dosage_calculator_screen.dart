import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cropshield_ai/core/constants/constants.dart';
import 'package:cropshield_ai/data/models/remedy.dart';

class DosageCalculatorScreen extends StatefulWidget {
  final Remedy remedy;

  const DosageCalculatorScreen({super.key, required this.remedy});

  @override
  State<DosageCalculatorScreen> createState() => _DosageCalculatorScreenState();
}

class _DosageCalculatorScreenState extends State<DosageCalculatorScreen> {
  final TextEditingController _fieldSizeController = TextEditingController();
  double? _calculatedDosage;
  String _selectedUnit = 'acres';

  @override
  void dispose() {
    _fieldSizeController.dispose();
    super.dispose();
  }

  void _calculateDosage() {
    final fieldSize = double.tryParse(_fieldSizeController.text);
    if (fieldSize == null || fieldSize <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid field size'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    double fieldSizeAcres = fieldSize;
    if (_selectedUnit == 'hectares') {
      fieldSizeAcres = fieldSize * 2.47105;
    } else if (_selectedUnit == 'sqmeters') {
      fieldSizeAcres = fieldSize / 4046.86;
    }

    final calculation = DosageCalculator.calculate(
      remedy: widget.remedy,
      fieldSizeAcres: fieldSizeAcres,
    );

    setState(() {
      _calculatedDosage = calculation.totalDosage;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dosage Calculator'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Remedy Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: widget.remedy.isOrganic
                                ? AppColors.success.withOpacity(0.1)
                                : AppColors.info.withOpacity(0.1),
                            borderRadius: AppRadius.radiusSm,
                          ),
                          child: Text(
                            widget.remedy.isOrganic ? 'Organic' : 'Chemical',
                            style: AppTypography.caption.copyWith(
                              color: widget.remedy.isOrganic
                                  ? AppColors.success
                                  : AppColors.info,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      widget.remedy.name,
                      style: AppTypography.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Standard dosage: ${widget.remedy.dosage}',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      'Application rate: ${widget.remedy.applicationRate} ${widget.remedy.unit}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Field Size Input
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Enter Field Size',
                      style: AppTypography.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _fieldSizeController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d+\.?\d{0,2}'),
                              ),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Field Size',
                              hintText: 'e.g., 2.5',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          flex: 1,
                          child: DropdownButtonFormField<String>(
                            value: _selectedUnit,
                            decoration: const InputDecoration(
                              labelText: 'Unit',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'acres',
                                child: Text('Acres'),
                              ),
                              DropdownMenuItem(
                                value: 'hectares',
                                child: Text('Hectares'),
                              ),
                              DropdownMenuItem(
                                value: 'sqmeters',
                                child: Text('Sq. Meters'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedUnit = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _calculateDosage,
                        icon: const Icon(Icons.calculate),
                        label: const Text('Calculate Dosage'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Calculated Dosage Result
            if (_calculatedDosage != null) ...[
              Card(
                color: AppColors.primary.withOpacity(0.05),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Required Dosage',
                        style: AppTypography.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Icon(
                            Icons.medication,
                            color: AppColors.primary,
                            size: 32,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              _formatDosage(_calculatedDosage!),
                              style: AppTypography.headlineLarge.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const Divider(),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Mix with appropriate amount of water as per instructions.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Application Instructions
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Application Instructions',
                        style: AppTypography.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ...List.generate(
                        widget.remedy.instructions.length,
                        (index) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  widget.remedy.instructions[index],
                                  style: AppTypography.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDosage(double dosage) {
    if (dosage >= 1000) {
      return '${(dosage / 1000).toStringAsFixed(2)} kg';
    }
    return '${dosage.toStringAsFixed(2)} ${widget.remedy.unit.contains('ml') ? 'ml' : 'g'}';
  }
}
