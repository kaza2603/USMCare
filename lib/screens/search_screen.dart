import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/products_model.dart';
import '../providers/products_provider.dart';
import '../services/assets_manager.dart';
import '../services/notifications.dart';
import '../widgets/error_widget.dart';
import '../widgets/no_result_found.dart';
import '../widgets/product/products_widget.dart';
import '../widgets/texts/title_text.dart';

class SearchScreen extends StatefulWidget {
  static const routeName = '/SearchScreen';
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  //with AutomaticKeepAliveClientMixin
  // @override
  // bool get wantKeepAlive => true;
  late TextEditingController _searchTextController;
  late FocusNode _searchTextFocusNode;
  // List<ProductModel> productListSearch = [];
  final bool _isFirstLoading = true;
  // bool? isOnWillPopScopeLoading;
  @override
  void initState() {
    _searchTextController = TextEditingController();
    _searchTextFocusNode = FocusNode();
    Notifications.requestPermission();
    super.initState();
  }

  @override
  void dispose() {
    _searchTextController.dispose();
    _searchTextFocusNode.dispose();
    super.dispose();
  }

  List<ProductModel> productListSearch = [];

  @override
  Widget build(BuildContext context) {
    //Notice the super-call here.
    // super.build(context);
    String? passedCategory =
        ModalRoute.of(context)!.settings.arguments as String?;
    final productsProvider = Provider.of<ProductsProvider>(context);
    final List<ProductModel> productsList = passedCategory == null
        ? productsProvider.getProducts
        : productsProvider.findByCategory(categoryName: passedCategory);

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: TitlesTextWidget(label: passedCategory ?? "Store products"),
        leading: Padding(
          padding: const EdgeInsets.only(left: 15, top: 5, bottom: 5),
          child: Image.asset(
            AssetsManager.logoUsmCare,
          ),
        ),
      ),
      body: WillPopScope(
        onWillPop: () async {
          // setState(() {
          //   isOnWillPopScopeLoading = true; //Not really needed
          // });
          // await productsProvider.fetchProducts();
          return true;
        },
        child: StreamBuilder<List<ProductModel>>(
            stream:
                productsProvider.fetchProductsStream(category: passedCategory),
            builder: (context, snapshot) {
              if (_searchTextFocusNode.hasFocus
                  ? false
                  : snapshot.connectionState == ConnectionState.waiting) {
                return //const LoadingWidget();
                    Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      AssetsManager.dogecoin,
                      height: 100,
                      width: 100,
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Material(
                            child: Text(
                          "Loading ...",
                          style: TextStyle(fontStyle: FontStyle.italic),
                        )),
                        // LoadingWidget(),
                      ],
                    ),
                  ],
                );
              } else if (snapshot.hasError) {
                return MyErrorWidget(
                  errorMessage: snapshot.error.toString(),
                );
              } else if (productsProvider.getProducts.isEmpty ||
                  snapshot.data == null) {
                return const NoResultFound(
                  message: "There is no products added yet",
                );
              }
              return GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await productsProvider.fetchProducts();
                      setState(() {
                        //   allProducts = productsProvider.getProducts;
                      });
                    },
                    child: Column(
                      children: [
                        const SizedBox(
                          height: 12,
                        ),
                        TextField(
                          controller: _searchTextController,
                          keyboardType: TextInputType.text,
                          focusNode: _searchTextFocusNode,
                          decoration: InputDecoration(
                            hintText: "Search",
                            filled: true,
                            fillColor: Theme.of(context).cardColor,
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _searchTextController.clear();
                                  _searchTextFocusNode.unfocus();
                                });
                              },
                              child: const Icon(
                                Icons.close,
                                color: Colors.red,
                              ),
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              productListSearch = productsProvider.searchQuery(
                                  searchText: value, list: snapshot.data!);
                            });
                          },
                          onSubmitted: (value) {
                            setState(() {
                              productListSearch = productsProvider.searchQuery(
                                  searchText: value, list: snapshot.data!);
                            });
                          },
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        if (_searchTextController.text.isNotEmpty &&
                            productListSearch.isEmpty) ...[
                          const NoResultFound(
                              message:
                                  'No products found!,\nPlease try different keyword'),
                        ],
                        Expanded(
                          child: DynamicHeightGridView(
                              itemCount: _searchTextController.text.isNotEmpty
                                  ? productListSearch.length
                                  : snapshot.data!.length,
                              crossAxisCount: 2,
                              builder: (ctx, index) {
                                return ProductsWidget(
                                  productId:
                                      _searchTextController.text.isNotEmpty
                                          ? productListSearch[index].productId
                                          : snapshot.data![index].productId,
                                );
                              }),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
      ),
    );
  }
}
