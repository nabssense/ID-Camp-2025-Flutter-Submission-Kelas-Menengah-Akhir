import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sushi_noi_restaurant_app/data/static/restaurant_list_search_result_state.dart';
import 'package:sushi_noi_restaurant_app/navigation.dart';
import 'package:sushi_noi_restaurant_app/provider/restaurant_list_search_provider.dart';
import 'package:sushi_noi_restaurant_app/widget/app_bar_custom.dart';
import 'package:sushi_noi_restaurant_app/widget/card_restaurant.dart';
import 'package:sushi_noi_restaurant_app/widget/loading.dart';

class SearchResultScreen extends StatefulWidget {
  final String searchQuery;

  const SearchResultScreen({super.key, required this.searchQuery});

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  late final TextEditingController _searchController = TextEditingController(
    text: widget.searchQuery,
  );
  @override
  void initState() {
    Future.microtask(() {
      if (mounted) {
        context.read<RestaurantListSearchProvider>().fetchRestaurantListSearch(
          widget.searchQuery,
        );
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            AppBarCustom(
              controller: _searchController,
              onSubmitted: (value) {
                      context
                          .read<RestaurantListSearchProvider>()
                          .fetchRestaurantListSearch(value);
                    },
              settingsShow: false,
              favoriteShow: false,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Consumer<RestaurantListSearchProvider>(
                builder: (context, value, child) {
                  return Text.rich(
                    TextSpan(
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      children: [
                        const TextSpan(text: 'Kamu lagi cari '),
                        TextSpan(
                          text: '"${_searchController.text}"',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Consumer<RestaurantListSearchProvider>(
                  builder: (context, value, child) {
                    return switch (value.resultState) {
                      RestaurantListSearchLoadingState() => Center(
                        child: Loading(),
                      ),
                      RestaurantListSearchErrorState() => Center(
                        child: Text(
                          'Maaf ada masalah dalam pencarian restoran',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                      ),
                      RestaurantListSearchNoneState() => Center(
                        child: Text(
                          'Restoran "${_searchController.text}" tidak ditemukan',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                      ),
                      RestaurantListSearchLoadedState(
                        restaurants: var dataRestaurants,
                      ) =>
                        ListView.separated(
                          scrollDirection: Axis.vertical,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 16),
                          itemCount: dataRestaurants.length,
                          itemBuilder: (context, index) {
                            final restaurant = dataRestaurants[index];
                            return CardRestaurant(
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
                            );
                          },
                        ),
                    };
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
