//Packages
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopsmart_users_en/extension/extension.dart';
import '../../admin/edit_upload_product_form.dart';
import '../../providers/cart_provider.dart';
import '../../providers/products_provider.dart';
import '../../providers/viewed_prod_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../screens/inner_screens/product_details.dart';
import '../../services/utils.dart';
import '../rounded_icon_btn.dart';
import '../texts/subtitle_text.dart';
import '../texts/title_text.dart';
import 'heart_btn.dart';
//Services

class ProductsWidget extends StatefulWidget {
  final bool isAdmin;
  final String productId;
  const ProductsWidget({
    Key? key,
    required this.productId,
    this.isAdmin = false,
  }) : super(key: key);
  @override
  State<ProductsWidget> createState() => _ProductsWidgetState();
}

class _ProductsWidgetState extends State<ProductsWidget> {
  @override
  Widget build(BuildContext context) {
    Size size = Utils(context).getScreenSize;
    final productsProvider = Provider.of<ProductsProvider>(context);
    final getCurrProduct = productsProvider.findByProdId(widget.productId);
    final wishlistProvider = Provider.of<WishlistProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);

    final viewedRecProvider = Provider.of<ViewedProdProvider>(context);
    return getCurrProduct == null
        ? const SizedBox.shrink()
        : Material(
            borderRadius: BorderRadius.circular(8.0),
            color: Theme.of(context).cardColor,
            child: InkWell(
              borderRadius: BorderRadius.circular(8.0),
              onTap: () async {
                if (widget.isAdmin) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditOrUploadProductScreen(
                        productModel: getCurrProduct,
                      ),
                    ),
                  );
                } else {
                  viewedRecProvider.addProductToHist(
                    productId: getCurrProduct.productId,
                    title: getCurrProduct.productTitle,
                    imageUrl: getCurrProduct.productImage,
                  );
                  await Navigator.pushNamed(
                    context,
                    ProductDetails.routeName,
                    arguments: getCurrProduct.productId,
                  );
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CachedNetworkImage(
                            height: size.height * 0.22,
                            width: double.infinity,
                            imageUrl: getCurrProduct.productImage,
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
                            errorWidget: (context, url, error) =>
                                Icon(Icons.error),
                          ),
                          // : FancyShimmerImage(
                          //   errorWidget: const Icon(
                          //     IconlyBold.danger,
                          //     color: Colors.red,
                          //     size: 28,
                          //   ),
                          //   height: size.height * 0.22,
                          //   width: double.infinity,
                          //   imageUrl: getCurrProduct.productImage,
                          //   boxFit: BoxFit.cover,
                          // ),
                        ),
                        Align(
                          alignment: Alignment.topRight,
                          child: Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Material(
                              borderRadius: BorderRadius.circular(6),
                              child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SubtitlesTextWidget(
                                      label:
                                          getCurrProduct.averageRating == null
                                              ? '-'
                                              : getCurrProduct.averageRating!
                                                  .toStringAsFixed(2)
                                                  .toString(),
                                      fontSize: 14,
                                    ),
                                    const SizedBox(width: 5),
                                    const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(left: 5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          flex: 5,
                          child: Text(
                            getCurrProduct.productTitle,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                            style: TextStyle(
                              fontSize: 17,
                              color: Utils(context).color,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(
                          width: 5,
                        ),
                        HeartBTN(
                          productId: getCurrProduct.productId,
                          isInWishlist: wishlistProvider.isProdInWishlist(
                            productId: getCurrProduct.productId,
                          ),
                        ),

                        // InkWell(
                        //   splashColor: Colors.transparent,
                        //   onTap: () {},
                        //   child: const Icon(IconlyBold.heart),
                        // ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: FittedBox(
                              child: TitlesTextWidget(
                                label: getCurrProduct.productPrice
                                    .toCurrencyFormat()
                                    .toString(),
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        ),
                        Flexible(
                          child: RoundedIconButton(
                            function: () async {
                              await addToCart(cartProvider, getCurrProduct);
                            },
                            icon: cartProvider.isProdInCart(
                                    productId: getCurrProduct.productId)
                                ? Icons.done_all
                                : Icons.add_shopping_cart_outlined,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 4,
                  ),
                ],
              ),
            ),
          );
  }

  Future<void> addToCart(cartProvider, getCurrProduct) async {
    if (cartProvider.isProdInCart(productId: getCurrProduct.productId)) {
      return;
    }
    await cartProvider.addToCartOnline(
      productId: widget.productId,
      q: 1,
      context: context,
    );
  }
}
