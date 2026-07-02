import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopsmart_users_en/extension/extension.dart';
import '../../models/products_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/viewed_prod_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../screens/inner_screens/product_details.dart';
import '../../services/screen_size.dart';
import '../texts/subtitle_text.dart';
import 'heart_btn.dart';

class LatestArrivalProductsWidget extends StatefulWidget {
  const LatestArrivalProductsWidget({Key? key}) : super(key: key);

  @override
  State<LatestArrivalProductsWidget> createState() =>
      _LatestArrivalProductsWidgetState();
}

class _LatestArrivalProductsWidgetState
    extends State<LatestArrivalProductsWidget> {
  @override
  Widget build(BuildContext context) {
    final productsModel = Provider.of<ProductModel>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    final wishlistProvider = Provider.of<WishlistProvider>(context);
    final viewedRecProvider = Provider.of<ViewedProdProvider>(context);
    final Size size = ScreenSize.getScreenSize(context);
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SizedBox(
        width: size.width * 0.45,
        child: Material(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              viewedRecProvider.addProductToHist(
                productId: productsModel.productId,
                title: productsModel.productTitle,
                imageUrl: productsModel.productImage,
              );
              await Navigator.pushNamed(context, ProductDetails.routeName,
                  arguments: productsModel.productId);
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: Hero(
                      tag: productsModel.productId,
                      child: CachedNetworkImage(
                        imageUrl: productsModel.productImage,
                        height: size.width * 0.28,
                        width: size.width * 0.28,
                        fit: BoxFit.contain,
                        progressIndicatorBuilder:
                            (context, url, downloadProgress) => Center(
                          child: SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                value: downloadProgress.progress),
                          ),
                        ),
                        errorWidget: (context, url, error) => Icon(Icons.error),
                      ),
                      // FancyShimmerImage(
                      //   imageUrl: productsModel.productImage,
                      //   height: size.width * 0.28,
                      //   width: size.width * 0.28,
                      //   boxFit: BoxFit.contain,
                      // ),
                    ),
                  ),
                  const SizedBox(
                    width: 5,
                  ),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          productsModel.productTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(
                          height: 6,
                        ),
                        FittedBox(
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () async {
                                  if (cartProvider.isProdInCart(
                                      productId: productsModel.productId)) {
                                    return;
                                  }
                                  await addToCart(cartProvider, productsModel);
                                },
                                icon: Icon(
                                  cartProvider.isProdInCart(
                                          productId: productsModel.productId)
                                      ? Icons.done_all
                                      : Icons.add_shopping_cart_outlined,
                                  size: 20,
                                  color: cartProvider.isProdInCart(
                                          productId: productsModel.productId)
                                      ? Colors.green
                                      : null,
                                ),
                              ),
                              HeartBTN(
                                productId: productsModel.productId,
                                isInWishlist: wishlistProvider.isProdInWishlist(
                                  productId: productsModel.productId,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FittedBox(
                          child: SubtitlesTextWidget(
                              label: productsModel.productPrice
                                  .toCurrencyFormat()
                                  .toString()),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> addToCart(cartProvider, getCurrProduct) async {
    if (cartProvider.isProdInCart(productId: getCurrProduct.productId)) {
      return;
    }
    await cartProvider.addToCartOnline(
      productId: getCurrProduct.productId,
      q: 1,
      context: context,
    );
  }
}
