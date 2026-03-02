import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sushi_noi_restaurant_app/navigation.dart';
import 'package:sushi_noi_restaurant_app/provider/local_database_provider.dart';
import 'package:sushi_noi_restaurant_app/widget/app_bar_custom.dart';
import 'package:sushi_noi_restaurant_app/widget/card_restaurant_favorite.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  @override
  void initState() {
    final localDatabaseProvider = context.read<LocalDatabaseProvider>();
    Future.microtask(() async {
      await localDatabaseProvider.loadAllRestaurantValue();
    });
    super.initState();
  }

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
                searchBarShow: true,
                favoriteShow: false,
                settingsShow: false,
              ),
              Expanded(
                child: Consumer<LocalDatabaseProvider>(
                  builder: (context, value, child) {
                    if (value.restaurantList == null) {
                      return const SizedBox();
                    }
                    final restaurantList = value.restaurantList!;
                    return SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Column(
                          spacing: 16,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [
                                Text(
                                  'Daftar Restoran Favorite',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineLarge
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                Text.rich(
                                  TextSpan(
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
                                        ),
                                    children: [
                                      const TextSpan(
                                        text:
                                            'Ahaaa, waktunya dateng ke resto nih. ',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            ListView.separated(
                              primary: false,
                              shrinkWrap: true,
                              itemCount: restaurantList.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 16),
                              itemBuilder: (context, index) {
                                final restaurant = restaurantList[index];
                                return SizedBox(
                                  width: double.infinity,
                                  child: CardRestaurantFavorite(
                                    restaurant: restaurant,
                                    onTap: () async {
                                      final largeImageUrl =
                                          'https://restaurant-api.dicoding.dev/images/large/${restaurant.pictureId}';
                                      await precacheImage(
                                        NetworkImage(largeImageUrl),
                                        context,
                                      );

                                      if (context.mounted) {
                                        Navigator.pushNamed(
                                          context,
                                          NavigationRoute.detailRoute.name,
                                          arguments: restaurant.id,
                                        );
                                      }
                                    },
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
