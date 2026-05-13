import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/shop_provider.dart';
import '../widgets/page_header.dart';
import '../widgets/product_card.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final favorites = provider.favorites;

    void showOfflineMessage() {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No internet connection. You cannot remove favorites offline.'),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 120),
              children: [
                const PageHeader(
                  title: 'Favorites',
                  subtitle: 'Saved devices with easy remove option',
                  icon: Icons.favorite_rounded,
                ),

                if (provider.isOffline)
                  _offlineBox(),

                if (favorites.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Center(
                      child: Text(
                        'No favorite devices yet',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    itemCount: favorites.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 210,
                      mainAxisSpacing: 22,
                      crossAxisSpacing: 22,
                      childAspectRatio: 0.62,
                    ),
                    itemBuilder: (context, index) {
                      final product = favorites[index];

                      return Stack(
                        children: [
                          ProductCard(product: product),
                          Positioned(
                            left: 10,
                            top: 10,
                            child: InkWell(
                              onTap: provider.isOffline
                                  ? showOfflineMessage
                                  : () async {
                                      await provider.toggleFavorite(product);

                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${product.name} removed from favorites',
                                          ),
                                          duration: const Duration(seconds: 1),
                                        ),
                                      );
                                    },
                              child: Container(
                                height: 34,
                                width: 34,
                                decoration: BoxDecoration(
                                  color: provider.isOffline
                                      ? Colors.grey
                                      : Colors.red,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  provider.isOffline
                                      ? Icons.lock_rounded
                                      : Icons.close_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _offlineBox() {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          Icon(Icons.wifi_off_rounded, color: Colors.orange),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Offline mode: you can view saved favorites only.',
              style: TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}