import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../models/orders_model_premium.dart';
import '../../../../providers/orders_provider_premium.dart';
import '../../../../services/global_method.dart';
import '../../../../services/utils.dart';
import '../../../../widgets/texts/subtitle_text.dart';
import '../../../../widgets/texts/title_text.dart';
import 'order_details.dart';

class OrdersWidgetPremium extends StatelessWidget {
  const OrdersWidgetPremium({
    Key? key,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final ordersProvider = Provider.of<OrdersProviderPremium>(context);
    final ordersModel = Provider.of<OrdersModelPremium>(context);
    final List<SubOrdersModel> subOrdersListById =
        ordersProvider.getSubOrdersBySharedOrderId(
      sharedOrderId: ordersModel.sharedOrderId,
    );

    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: Card(
        elevation: 0.2,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderDetails(ordersModel: ordersModel),
                ),
              );
            },
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Flexible(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TitlesTextWidget(
                            label: ordersModel.sharedOrderId,
                            fontSize: 12,
                            maxLines: 1,
                          ),
                          const SizedBox(
                            height: 4,
                          ),
                          TitlesTextWidget(
                            label:
                                "\RM${double.parse(ordersModel.totalPrice).toStringAsFixed(2)}",
                            fontSize: 16,
                            color: Colors.blue,
                          ),
                          const SizedBox(
                            height: 4,
                          ),
                          SubtitlesTextWidget(
                            label: GlobalMethods.timeAgoFromTimeStamp(
                              timestamp: ordersModel.orderDate,
                            ),
                            fontSize: 12,
                          ),
                          // SubtitlesTextWidget(
                          //   label: GlobalMethods.formatTimeStamp(
                          //       timestamp: ordersModel.orderDate),
                          //   fontSize: 12,
                          // ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      flex: 2,
                      child: FittedBox(
                        child: Row(
                          children: [
                            TitlesTextWidget(
                              label: ordersModel.orderStatus.toUpperCase(),
                              fontSize: 12,
                              color: ordersModel.orderStatus.toLowerCase() ==
                                      "in-process".toLowerCase()
                                  ? Colors.blue
                                  : Colors.green,
                            ),
                            const SizedBox(
                              width: 5,
                            ),
                            Icon(
                              ordersModel.orderStatus.toLowerCase() ==
                                      "in-process".toLowerCase()
                                  ? Icons.check_box_outline_blank_sharp
                                  : Icons.check_box,
                              size: 20,
                              color: Utils(context).color,
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
                const Divider(),
                Hero(
                  transitionOnUserGestures: true,
                  tag: ordersModel.sharedOrderId,
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: subOrdersListById.length,
                    itemBuilder: (context, index) {
                      return ChangeNotifierProvider.value(
                        value: subOrdersListById[index],
                        child: const SubOrdersWidget(),
                      );
                    },
                  ),
                ),
                // if  if (ordersModel.orderStatus.toLowerCase() == "completed".toLowerCase())
                if (ordersModel.orderStatus.toLowerCase() ==
                    "completed".toLowerCase()) ...[
                  Align(
                    alignment: Alignment.topRight,
                    child: OutlinedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        //Style the text

                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                          30,
                        )),
                        //Style the border
                        side: const BorderSide(
                          color: Colors.yellow,
                          width: 2,
                        ),
                        backgroundColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12.0, vertical: 0),
                      ),
                      child: Text(
                        "Give Feedback",
                        style: TextStyle(
                          color: Utils(context).color,
                        ),
                      ),
                    ),
                  ),
                ],

                //     if (ordersModel.orderStatus.toLowerCase() ==  "in-process".toLowerCase())
                if (ordersModel.orderStatus.toLowerCase() ==
                    "in-process".toLowerCase()) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Flexible(
                      //   child: CustomElevatedButton(
                      //     buttonText: "Add to cart",
                      //     borderRadius: 30,
                      //     color: Colors.blue,
                      //     elevation: 0,
                      //     fontSize: 16,
                      //     horizontalPadding: 12.0,
                      //     fct: () {},
                      //   ),
                      // ),
                      // const SizedBox(
                      //   width: 15,
                      // ),
                      OutlinedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          //Style the text

                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                            30,
                          )),
                          //Style the border
                          side: const BorderSide(
                            color: Colors.white,
                            width: 2,
                          ),
                          backgroundColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12.0, vertical: 0),
                        ),
                        child: Text(
                          "",
                          style: TextStyle(
                            color: Utils(context).color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // const Divider(thickness: 4),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SubOrdersWidget extends StatelessWidget {
  const SubOrdersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final subOrdersModel = Provider.of<SubOrdersModel>(context);

    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: subOrdersModel.imageUrl,
                  // boxFit: BoxFit.contain,
                  height: 88,
                  width: 82,
                  progressIndicatorBuilder: (context, url, downloadProgress) =>
                      Center(
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          value: downloadProgress.progress),
                    ),
                  ),
                  errorWidget: (context, url, error) => Icon(Icons.error),
                ),
                //  FancyShimmerImage(
                //   imageUrl: subOrdersModel.imageUrl,
                //   // boxFit: BoxFit.contain,
                //   height: 88,
                //   width: 82,
                // ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TitlesTextWidget(
                      label: subOrdersModel.title,
                      fontSize: 14,
                      maxLines: 2,
                    ),
                    const SizedBox(
                      height: 4,
                    ),
                    const SizedBox(
                      height: 12,
                    ),
                    Row(
                      children: [
                        SubtitlesTextWidget(
                          label:
                              "\RM${double.parse(subOrdersModel.productPrice.replaceAll(',', '')) * int.parse(subOrdersModel.quantity)}",
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        const Spacer(),
                        SubtitlesTextWidget(
                          label: 'Qty: ${subOrdersModel.quantity}',
                          fontSize: 12,
                        ),
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
          // const Divider(),
          const SizedBox(
            height: 12,
          ),
        ],
      ),
    );
  }
}
