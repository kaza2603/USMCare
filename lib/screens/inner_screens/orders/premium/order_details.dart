/*import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:provider/provider.dart';
import '../../../../models/orders_model_premium.dart';
import '../../../../providers/orders_provider_premium.dart';
import '../../../../services/global_method.dart';
import '../../../../services/utils.dart';
import '../../../../widgets/go_back_widget.dart';
import '../../../../widgets/texts/subtitle_text.dart';
import '../../../../widgets/texts/title_text.dart';
import '../order_summary.dart';
import 'orders_widget.dart';

class OrderDetails extends StatelessWidget {
  const OrderDetails({super.key, required this.ordersModel});
  final OrdersModelPremium ordersModel;

  @override
  Widget build(BuildContext context) {
    final ordersProvider = Provider.of<OrdersProviderPremium>(context);

    final List<SubOrdersModel> subOrdersListById =
        ordersProvider.getSubOrdersBySharedOrderId(
      sharedOrderId: ordersModel.sharedOrderId,
    );

    return Scaffold(
      appBar: AppBar(
        title: const TitlesTextWidget(
          label: "Order details",
        ),
        leading: const GoBackWidget(),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Utils(context).color),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.info_outline),
                          const SizedBox(
                            width: 15,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              const SubtitlesTextWidget(
                                label: 'Purchase Number',
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              SubtitlesTextWidget(
                                label: ordersModel.sharedOrderId,
                                fontSize: 12,
                              ),
                            ],
                          ),
                        ],
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: null,
                        // contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          IconlyBold.calendar,
                        ),
                        title: const SubtitlesTextWidget(
                          label: 'Order Date',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        trailing: SubtitlesTextWidget(
                          label: GlobalMethods.timeAgoFromTimeStamp(
                            timestamp: ordersModel.orderDate,
                          ),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: 36,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SubtitlesTextWidget(
                    label: 'Purchased Item’s',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  SubtitlesTextWidget(
                    label: 'Items: ${subOrdersListById.length}',
                    fontSize: 16,
                  ),
                ],
              ),
              const SizedBox(
                height: 24,
              ),
              Hero(
                transitionOnUserGestures: true,
                tag: ordersModel.sharedOrderId,
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: 3,
                  itemBuilder: (context, index) {
                    return ChangeNotifierProvider.value(
                      value: subOrdersListById[index],
                      child: const SubOrdersWidget(),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              // order summary
              OrderSummaryWidget(subtotal: ordersModel.totalPrice),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
*/

import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:provider/provider.dart';
import '../../../../models/orders_model_premium.dart';
import '../../../../providers/orders_provider_premium.dart';
import '../../../../services/global_method.dart';
import '../../../../services/utils.dart';
import '../../../../widgets/go_back_widget.dart';
import '../../../../widgets/texts/subtitle_text.dart';
import '../../../../widgets/texts/title_text.dart';
import '../order_summary.dart';
import 'orders_widget.dart';

class OrderDetails extends StatelessWidget {
  const OrderDetails({super.key, required this.ordersModel});
  final OrdersModelPremium ordersModel;

  @override
  Widget build(BuildContext context) {
    final ordersProvider = Provider.of<OrdersProviderPremium>(context);

    final List<SubOrdersModel> subOrdersListById =
        ordersProvider.getSubOrdersBySharedOrderId(
      sharedOrderId: ordersModel.sharedOrderId,
    );

    return Scaffold(
      appBar: AppBar(
        title: const TitlesTextWidget(
          label: "Order details",
        ),
        leading: const GoBackWidget(),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Utils(context).color),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.info_outline),
                          const SizedBox(
                            width: 15,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              const SubtitlesTextWidget(
                                label: 'Purchase Number',
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              SubtitlesTextWidget(
                                label: ordersModel.sharedOrderId,
                                fontSize: 12,
                              ),
                            ],
                          ),
                        ],
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: null,
                        leading: const Icon(
                          IconlyBold.calendar,
                        ),
                        title: const SubtitlesTextWidget(
                          label: 'Order Date',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        trailing: SubtitlesTextWidget(
                          label: GlobalMethods.timeAgoFromTimeStamp(
                            timestamp: ordersModel.orderDate,
                          ),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: 36,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SubtitlesTextWidget(
                    label: 'Purchased Item’s',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  SubtitlesTextWidget(
                    label: 'Items: ${subOrdersListById.length}',
                    fontSize: 16,
                  ),
                ],
              ),
              const SizedBox(
                height: 24,
              ),
              subOrdersListById.isNotEmpty
                  ? ListView.builder(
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
                    )
                  : const Center(
                      child: Text('No items found in this order.'),
                    ),
              const SizedBox(height: 16),
              // Order summary
              OrderSummaryWidget(subtotal: ordersModel.totalPrice),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
