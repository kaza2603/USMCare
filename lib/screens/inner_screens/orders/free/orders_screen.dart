import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/orders_provider_free.dart';
import '../../../../services/assets_manager.dart';
import '../../../../widgets/empty_bag.dart';
import '../../../../widgets/error_widget.dart';
import '../../../../widgets/go_back_widget.dart';
import '../../../../widgets/texts/title_text.dart';
import 'orders_widget.dart';

class OrdersScreenFree extends StatefulWidget {
  static const routeName = '/OrderScreen';

  const OrdersScreenFree({Key? key}) : super(key: key);

  @override
  State<OrdersScreenFree> createState() => _OrdersScreenFreeState();
}

class _OrdersScreenFreeState extends State<OrdersScreenFree> {
  @override
  Widget build(BuildContext context) {
    final ordersProviderFree = Provider.of<OrdersProviderFree>(context);
    return Scaffold(
      appBar: AppBar(
        leading: const GoBackWidget(),
        title: const TitlesTextWidget(
          label: 'Placed orders',
        ),
      ),
      body: FutureBuilder(
          future: ordersProviderFree.fetchOrders(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return MyErrorWidget(
                  errorMessage: "An error has been occur ${snapshot.error}");
            }
            if (!snapshot.hasData && ordersProviderFree.getOrders.isEmpty) {
              return EmptyBagWidget(
                  imagePath: AssetsManager.orderBag,
                  title: "No orders has been placed yet",
                  subtitle: "",
                  buttonText: "Shop now");
            }
            return ListView.separated(
              // shrinkWrap: true,
              // physics: const NeverScrollableScrollPhysics(),
              itemCount: ordersProviderFree.getOrders.length,
              itemBuilder: (ctx, index) {
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                  child: ChangeNotifierProvider.value(
                    value: ordersProviderFree.getOrders[index],
                    child: OrdersWidgetFree(
                        ordersModelFree: ordersProviderFree.getOrders[index]),
                  ),
                );
              },
              separatorBuilder: (BuildContext context, int index) {
                return const Divider();
              },
            );
          }),
    );
  }
}
