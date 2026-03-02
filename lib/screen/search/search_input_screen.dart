import 'package:flutter/material.dart';
import 'package:sushi_noi_restaurant_app/navigation.dart';
import 'package:sushi_noi_restaurant_app/widget/app_bar_custom.dart';

class SearchInputScreen extends StatefulWidget {
  const SearchInputScreen({super.key});

  @override
  State<SearchInputScreen> createState() => _SearchInputScreenState();
}

class _SearchInputScreenState extends State<SearchInputScreen> {
  late final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              AppBarCustom(
                controller: _searchController,
                onSubmitted: (value) => {
                  Navigator.pushNamed(
                    context,
                    NavigationRoute.searchResultRoute.name,
                    arguments: value,
                  ),
                },
                autofocus: true,
                settingsShow: false,
                favoriteShow: false,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Text(
                    'Cari restoran favoritmu dengan mengetik nama restoran di atas, lalu tekan enter untuk melihat hasil pencarian.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withAlpha(150),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
