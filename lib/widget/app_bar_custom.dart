import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:sushi_noi_restaurant_app/navigation.dart';

class AppBarCustom extends StatelessWidget {
  const AppBarCustom({
    super.key,
    this.title = 'Judul',
    this.titleShow = false,
    this.searchBarShow = true,
    this.favoriteShow = true,
    this.settingsShow = true,
    this.controller,
    this.onSubmitted,
    this.autofocus = false,
  });

  final String title;
  final bool titleShow;
  final bool searchBarShow;
  final bool favoriteShow;
  final bool settingsShow;
  final TextEditingController? controller;
  final void Function(String)? onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final bool canPop = ModalRoute.of(context)?.canPop ?? false;
    final double leftPadding = canPop ? 12.0 : 16.0;

    final currentRoute = ModalRoute.of(context)?.settings.name;
    final isAtInputScreen =
        currentRoute == NavigationRoute.searchInputRoute.name;
    final isAtSearchResultScreen =
        currentRoute == NavigationRoute.searchResultRoute.name;

    return Container(
      padding: EdgeInsets.only(left: leftPadding, right: 16, top: 8, bottom: 8),
      child: Row(
        spacing: 8,
        children: [
          if (canPop)
            IconButton(
              icon: PhosphorIcon(
                PhosphorIcons.caretLeft(PhosphorIconsStyle.regular),
                color: Theme.of(context).colorScheme.onSurface,
                size: 32,
              ),
              onPressed: () {
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
            ),

          Expanded(
            child: Row(
              spacing: 8,
              children: [
                if (searchBarShow)
                  Expanded(
                    child: GestureDetector(
                      onTap: isAtSearchResultScreen || isAtInputScreen
                          ? null
                          : () => Navigator.pushNamed(
                              context,
                              NavigationRoute.searchInputRoute.name,
                            ),
                      child: AbsorbPointer(
                        absorbing: isAtSearchResultScreen || isAtInputScreen
                            ? false
                            : true,
                        child: TextField(
                          autofocus: autofocus,
                          controller: controller,
                          onSubmitted: onSubmitted,
                          readOnly: !(isAtSearchResultScreen || isAtInputScreen),
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                            hintText: 'Cari Restoran Tujuan',
                            hintStyle: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface.withAlpha(50),
                                ),
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Theme.of(
                              context,
                            ).colorScheme.surfaceContainer,
                            iconColor: Theme.of(context).colorScheme.onSurface,
                          ),
                          cursorColor: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                if (titleShow)
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.normal,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                    ),
                  ),
              ],
            ),
          ),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (favoriteShow)
                IconButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    NavigationRoute.favoriteRoute.name,
                  ),
                  icon: PhosphorIcon(
                    PhosphorIcons.heart(PhosphorIconsStyle.regular),
                    color: Theme.of(context).colorScheme.onSurface,
                    size: 32,
                  ),
                ),
              if (settingsShow)
                IconButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    NavigationRoute.settingsRoute.name,
                  ),
                  icon: PhosphorIcon(
                    PhosphorIcons.gearSix(PhosphorIconsStyle.regular),
                    color: Theme.of(context).colorScheme.onSurface,
                    size: 32,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
