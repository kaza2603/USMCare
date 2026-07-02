import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:provider/provider.dart';
import 'package:shopsmart_users_en/extension/extension.dart';
import '../../models/cart_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/products_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../services/global_method.dart';
import '../../services/utils.dart';
import '../../widgets/product/heart_btn.dart';
import '../../widgets/texts/subtitle_text.dart';
import 'quantity_btm_sheet.dart';

class CartWidget extends StatelessWidget {
  const CartWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final cartModel = Provider.of<CartModel>(context);
    final productsProvider = Provider.of<ProductsProvider>(context);
    final getCurrProduct = productsProvider.findByProdId(cartModel.productId);
    final wishlistProvider = Provider.of<WishlistProvider>(context);
    Size size = Utils(context).getScreenSize;
    return getCurrProduct == null
        ? const SizedBox.shrink()
        : FittedBox(
            child: IntrinsicWidth(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  // crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        height: size.height * 0.2,
                        width: size.height * 0.2,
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
                        errorWidget: (context, url, error) => Icon(Icons.error),
                      ),
                      // FancyShimmerImage(
                      //   errorWidget: const Icon(
                      //     IconlyBold.danger,
                      //     color: Colors.red,
                      //     size: 28,
                      //   ),
                      //   height: size.height * 0.2,
                      //   width: size.height * 0.2,
                      //   imageUrl: getCurrProduct.productImage,
                      //   boxFit: BoxFit.contain,
                      // ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    IntrinsicWidth(
                      child: Column(
                        // mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: size.width * 0.6,
                                child: Text(
                                  getCurrProduct.productTitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              Column(
                                children: [
                                  IconButton(
                                    onPressed: () async {
                                      await GlobalMethods.warningOrErrorDialog(
                                          subtitle: "Remove from cart?",
                                          fct: () async {
                                            await cartProvider
                                                .removeCartItemFromFirebase(
                                              cartId: cartModel.cartId,
                                              productId:
                                                  getCurrProduct.productId,
                                              qty: cartModel.quantity,
                                            );
                                          },
                                          context: context);
                                    },
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      // color: Colors.red,
                                      size: 20,
                                    ),
                                  ),
                                  HeartBTN(
                                    productId: getCurrProduct.productId,
                                    isInWishlist:
                                        wishlistProvider.isProdInWishlist(
                                      productId: getCurrProduct.productId,
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            // mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: SubtitlesTextWidget(
                                  label: getCurrProduct.productPrice
                                      .toCurrencyFormat()!,
                                ),
                              ),
                              const Spacer(),
                              Expanded(
                                  child: OutlinedButton.icon(
                                      onPressed: () async {
                                        await showModalBottomSheet(
                                            context: context,
                                            builder: (context) {
                                              return QuantityBottomSheetWidget(
                                                cartModel: cartModel,
                                              );
                                            });
                                      },
                                      icon: const Icon(IconlyLight.arrowDown2),
                                      label:
                                          Text("Qty: ${cartModel.quantity}")))
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
  }
}
