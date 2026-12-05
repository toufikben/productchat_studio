import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t?.recipesTitle ?? 'Recipes')),
      body: ListView(
        children: [
          _recipe(
            Icons.crop_free,
            t?.recipeCleanTitle ?? 'Clean background',
            t?.recipeCleanBody ??
                'Remove the background locally, then review the transparent '
                    'output.',
          ),
          _recipe(
            Icons.wb_sunny_outlined,
            t?.recipeShadowTitle ?? 'Product shadow',
            t?.recipeShadowBody ??
                'Ground the product with a shadow derived from its own depth. '
                    'Pro or Lifetime required.',
          ),
          _recipe(
            Icons.photo_size_select_large,
            t?.recipeExportTitle ?? 'Prepare for export',
            t?.recipeExportBody ??
                'Choose output format and size after reviewing the edit.',
          ),
        ],
      ),
    );
  }

  Widget _recipe(IconData icon, String title, String body) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(body),
      );
}
