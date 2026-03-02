import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sushi_noi_restaurant_app/data/static/restaurant_list_result_state.dart';
import 'package:sushi_noi_restaurant_app/navigation.dart';
import 'package:sushi_noi_restaurant_app/provider/restaurant_list_provider.dart';
import 'package:sushi_noi_restaurant_app/widget/app_bar_custom.dart';
import 'package:sushi_noi_restaurant_app/widget/card_restaurant.dart';
import 'package:sushi_noi_restaurant_app/widget/loading.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    Future.microtask(() {
      if (mounted) {
        context.read<RestaurantListProvider>().fetchRestaurantList();
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppBarCustom(),
              Expanded(
                child: Consumer<RestaurantListProvider>(
                  builder: (context, value, child) {
                    return switch (value.resultState) {
                      RestaurantListLoadingState() => Center(child: Loading()),
                      RestaurantListErrorState() => const Center(
                        child: Text(
                          'Maaf, data restoran tidak dapat ditemukan',
                        ),
                      ),
                      RestaurantListLoadedState(
                        restaurants: var dataRestaurants,
                      ) =>
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: CustomScrollView(
                            slivers: [
                              SliverToBoxAdapter(
                                child: Text.rich(
                                  TextSpan(
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineLarge
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
                                        ),
                                    children: [
                                      const TextSpan(
                                        text: 'Kamu lagi lapar nih ya, ',
                                      ),
                                      TextSpan(
                                        text: 'Mau makan di mana?',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SliverToBoxAdapter(
                                child: SizedBox(height: 16),
                              ),
                              SliverList.separated(
                                itemCount: dataRestaurants.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 16),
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
                            ],
                          ),
                        ),
                      _ => const SizedBox(),
                    };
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
