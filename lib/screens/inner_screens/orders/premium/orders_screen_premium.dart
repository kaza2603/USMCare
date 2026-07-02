import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../consts/constants.dart';
import '../../../../loading_manager.dart';
import '../../../../providers/orders_provider_premium.dart';
import '../../../../widgets/error_widget.dart';
import '../../../../widgets/go_back_widget.dart';
import '../../../../widgets/no_result_found.dart';
import '../../../../widgets/texts/title_text.dart';
import 'orders_widget.dart';

class OrdersScreenPremium extends StatefulWidget {
  static const routeName = '/OrdersScreenPremium';
  const OrdersScreenPremium({Key? key}) : super(key: key);

  @override
  State<OrdersScreenPremium> createState() => _OrdersScreenPremiumState();
}

class _OrdersScreenPremiumState extends State<OrdersScreenPremium>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: Constants.ordersOptions.length,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordersProvider = Provider.of<OrdersProviderPremium>(context);

    return Scaffold(
      appBar: AppBar(
        title: const TitlesTextWidget(
          label: "Your Orders",
        ),
        leading: const GoBackWidget(),
      ),
      body: StreamBuilder(
          stream: ordersProvider.fetchOrdersStream(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              // log(" snapshot ${snapshot.error}");
              return MyErrorWidget(
                errorMessage: snapshot.error.toString(),
              );
            }

            return LoadingManager(
              isLoading: snapshot.connectionState == ConnectionState.waiting,
              child: Column(
                children: [
                  TabBar(
                    controller: _tabController,
                    // labelColor: Utils(context).color,
                    unselectedLabelColor: Colors.grey,
                    tabs: Constants.ordersOptions.map((option) {
                      return Tab(
                        text: option,
                      );
                    }).toList(),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: Constants.ordersOptions.map((option) {
                        final filteredOrders = ordersProvider.getFilteredOrders(
                            orderStatus: option.toLowerCase());
                        return filteredOrders.isEmpty
                            ? const NoResultFound(
                                message: "Nothing here yet",
                              )
                            : Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6.0,
                                  vertical: 6,
                                ),
                                child: ListView.builder(
                                    // shrinkWrap: true,
                                    // physics: const NeverScrollableScrollPhysics(),
                                    itemCount: filteredOrders.length,
                                    itemBuilder: (ctx, index) {
                                      return ChangeNotifierProvider.value(
                                        value: filteredOrders[index],
                                        child: const OrdersWidgetPremium(),
                                      );
                                    }),
                              );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            );
          }),
    );
  }
}
