import 'package:flutter/material.dart';

import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class NutritionCardNew extends StatelessWidget {
  final String title;
  final String description;
  final String sugar;
  final String protein;
  final String fibers;
  final String fats;

  const NutritionCardNew({
    super.key,
    required this.title,
    required this.description,
    this.sugar = '',
    this.protein = '',
    this.fibers = '',
    this.fats = '',
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final macros = <(String, String)>[
      if (sugar.trim().isNotEmpty) (l10n.aiCaloriesSugar, sugar.trim()),
      if (protein.trim().isNotEmpty) (l10n.aiCaloriesProtein, protein.trim()),
      if (fibers.trim().isNotEmpty) (l10n.aiCaloriesFibers, fibers.trim()),
      if (fats.trim().isNotEmpty) (l10n.aiCaloriesFats, fats.trim()),
    ];
    final hasDescription = description.trim().isNotEmpty;

    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: AppColor.backgroundColor,
      margin: const EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColor.primaryText,
              ),
            ),
            const SizedBox(height: 10),
            if (hasDescription)
              Text(
                description,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColor.black,
                  fontFamily: AppStrings.fontFamilyBody,
                ),
              ),
            if (macros.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    for (final macro in macros)
                      Text(
                        '${macro.$1}: ${macro.$2}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColor.black,
                        ),
                      ),
                  ],
                ),
              ),
            if (!hasDescription && macros.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  l10n.aiCaloriesNoValues,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColor.gray,
                    fontFamily: AppStrings.fontFamilyBody,
                  ),
                ),
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
