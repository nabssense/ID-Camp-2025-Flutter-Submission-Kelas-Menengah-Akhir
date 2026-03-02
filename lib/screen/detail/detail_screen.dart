import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';
import 'package:sushi_noi_restaurant_app/data/model/restaurant.dart';
import 'package:sushi_noi_restaurant_app/data/model/restaurant_detail.dart';
import 'package:sushi_noi_restaurant_app/provider/local_database_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/restaurant_detail_provider.dart';
import 'package:sushi_noi_restaurant_app/data/static/restaurant_detail_result_state.dart';
import 'package:sushi_noi_restaurant_app/widget/app_bar_custom.dart';
import 'package:sushi_noi_restaurant_app/widget/card_product.dart';
import 'package:sushi_noi_restaurant_app/widget/card_review.dart';
import 'package:sushi_noi_restaurant_app/widget/loading.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.id});

  final String id;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<RestaurantDetailProvider>().fetchRestaurantDetail(widget.id);
      context.read<LocalDatabaseProvider>().checkItemFavorite(widget.id);
      context.read<LocalDatabaseProvider>().loadRestaurantValueById(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppBarCustom(
              title: 'Detail Restoran',
              titleShow: true,
              searchBarShow: false,
              favoriteShow: true,
              settingsShow: false,
            ),
            Expanded(
              child: Consumer<RestaurantDetailProvider>(
                builder: (context, value, child) {
                  return switch (value.resultState) {
                    RestaurantDetailLoadingState() => const Center(
                      child: Loading(),
                    ),
                    RestaurantDetailErrorState() => const Center(
                      child: Text(
                        'Maaf data restoran tidak berhasil ditemukan',
                      ),
                    ),
                    RestaurantDetailLoadedState(
                      restaurant: var dataRestaurant,
                    ) =>
                      BodyDetailScreen(restaurant: dataRestaurant),
                    _ => const SizedBox(),
                  };
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 10,
                spreadRadius: 0,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Consumer<LocalDatabaseProvider>(
            builder: (context, dbProvider, child) {
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: dbProvider.isFavorite
                      ? Theme.of(context).colorScheme.surfaceContainerLowest
                      : Theme.of(context).colorScheme.primary,
                  foregroundColor: dbProvider.isFavorite
                      ? Theme.of(context).colorScheme.onSurface
                      : Theme.of(context).colorScheme.onPrimary,
                  side: BorderSide(
                    width: dbProvider.isFavorite ? 1 : 0,
                    color: dbProvider.isFavorite
                        ? Theme.of(context).colorScheme.onSurface
                        : Colors.transparent,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onPressed: () async {
                  final detailProvider = context
                      .read<RestaurantDetailProvider>();

                  if (detailProvider.resultState
                      is RestaurantDetailLoadedState) {
                    final restaurantDetail =
                        (detailProvider.resultState
                                as RestaurantDetailLoadedState)
                            .restaurant;

                    if (dbProvider.isFavorite) {
                      await dbProvider.removeRestaurantValueById(
                        restaurantDetail.id,
                      );
                    } else {
                      final restaurant = Restaurant(
                        id: restaurantDetail.id,
                        name: restaurantDetail.name,
                        description: restaurantDetail.description,
                        pictureId: restaurantDetail.pictureId,
                        city: restaurantDetail.city,
                        rating: restaurantDetail.rating,
                      );

                      await dbProvider.saveRestaurantValue(restaurant);
                    }

                    if (context.mounted) {
                      final snackBarMessage = dbProvider.isFavorite
                          ? "Restoran berhasil di simpan ke Favorit"
                          : "Restoran telah dihapus dari Favorit";
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(snackBarMessage)));
                    }
                    dbProvider.loadAllRestaurantValue();
                  }
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        dbProvider.isFavorite
                            ? 'Hapus dari Favorite'
                            : 'Tambahkan ke Favorite',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: dbProvider.isFavorite
                                  ? Theme.of(context).colorScheme.onSurface
                                  : Theme.of(context).colorScheme.onPrimary,
                            ),
                      ),
                    ),
                    Icon(
                      dbProvider.isFavorite
                          ? PhosphorIconsFill.heart
                          : PhosphorIconsRegular.heart,
                      size: 32,
                      color: dbProvider.isFavorite
                          ? Colors.pinkAccent
                          : Theme.of(context).colorScheme.onPrimary,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class BodyDetailScreen extends StatelessWidget {
  const BodyDetailScreen({super.key, required this.restaurant});

  final RestaurantDetail restaurant;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListView(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 32,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  restaurant.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                ),
                                Text(
                                  restaurant.city,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                ),
                                Text(
                                  restaurant.address,
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              Icon(Icons.star, color: Colors.amber, size: 48),
                              Text(
                                restaurant.rating.toString(),
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Hero(
                        tag: 'restaurant_image_${restaurant.id}',
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          clipBehavior: Clip.hardEdge,
                          child: CachedNetworkImage(
                            imageUrl:
                                'https://restaurant-api.dicoding.dev/images/large/${restaurant.pictureId}',
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          Text(
                            "Description",
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                          ),
                          ReadMoreText(
                            restaurant.description,
                            trimMode: TrimMode.Line,
                            trimLines: 2,
                            trimCollapsedText: 'Show more',
                            trimExpandedText: 'Show less',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),

                            colorClickableText: Theme.of(
                              context,
                            ).colorScheme.primary,
                            postDataTextStyle: Theme.of(context)
                                .textTheme
                                .headlineLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                            lessStyle: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primaryContainer,
                                ),
                            moreStyle: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          Text(
                            "Categories",
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                          ),
                          Text(
                            restaurant.categories.map((e) => e.name).join(', '),
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          Text(
                            'Foods',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 80,
                            child: ListView.separated(
                              clipBehavior: Clip.none,
                              shrinkWrap: true,
                              scrollDirection: Axis.horizontal,
                              itemCount: restaurant.menus.foods.length,
                              itemBuilder: (context, index) {
                                final menu = restaurant.menus.foods[index];
                                return CardProduct(onTap: () {}, menu: menu);
                              },
                              separatorBuilder: (context, index) =>
                                  const SizedBox(width: 16),
                            ),
                          ),

                          const SizedBox(height: 16),
                          Text(
                            'Drinks',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 80,
                            child: ListView.separated(
                              clipBehavior: Clip.none,
                              shrinkWrap: true,
                              scrollDirection: Axis.horizontal,
                              itemCount: restaurant.menus.drinks.length,
                              itemBuilder: (context, index) {
                                final menu = restaurant.menus.drinks[index];
                                return CardProduct(onTap: () {}, menu: menu);
                              },
                              separatorBuilder: (context, index) =>
                                  const SizedBox(width: 16),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Rating',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                          ),
                          Text(
                            restaurant.rating.toString(),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                          ),
                        ],
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 260),
                        child: ListView.separated(
                          clipBehavior: Clip.none,
                          shrinkWrap: true,
                          scrollDirection: Axis.horizontal,
                          itemCount: restaurant.customerReviews.length,
                          itemBuilder: (context, index) {
                            final review = restaurant.customerReviews[index];
                            return CardReview(review: review);
                          },
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 16),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
