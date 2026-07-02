import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../loading_manager.dart';
import '../../providers/address_provider.dart';
import '../../services/assets_manager.dart';
import '../../widgets/texts/subtitle_text.dart';
import '../../widgets/texts/title_text.dart';
import '../../widgets/address_widget.dart';
import '../../widgets/go_back_widget.dart';
import 'address_form.dart';

class AddressScreen extends StatefulWidget {
  static const routeName = '/AddressScreen';
  const AddressScreen({Key? key}) : super(key: key);

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  bool _isLoading = true;
  Future<void> loadAddresses() async {
    // log("loadAddresses");
    if (!_isLoading) {
      return;
    }
    final addressProvider =
        Provider.of<AddressProvider>(context, listen: false);
    await addressProvider.fetchAddresses(); // wait for the data to be fetched
    setState(() {
      _isLoading = false;
    });
  }

  @override
  void didChangeDependencies() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await loadAddresses();
    });

    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final addressProvider = Provider.of<AddressProvider>(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: TitlesTextWidget(
          label: _isLoading ? "Loading" : "Address screen",
        ),
        centerTitle: false,
        leading: const GoBackWidget(),
        actions: [
          IconButton(
            onPressed: () async {
              setState(() {
                _isLoading = true;
              });
              await loadAddresses();
            },
            icon: const Icon(
              Icons.refresh,
              color: Colors.blue,
            ),
          ),
        ],
      ),
      body: LoadingManager(
        isLoading: _isLoading,
        child: RefreshIndicator(
          // displacement: 200,
          onRefresh: () async {
            setState(() {
              _isLoading = true;
            });
            await loadAddresses();
          },
          child: addressProvider.getAddressess.isEmpty
              ? Column(
                  children: [
                    Visibility(
                      visible: addressProvider.getAddressess.isEmpty,
                      child: const SizedBox(
                        height: 30,
                      ),
                    ),
                    const SizedBox(
                      height: 12,
                    ),
                    Image.asset(AssetsManager.mapRounded),
                    const SizedBox(
                      height: 12,
                    ),
                    const SubtitlesTextWidget(
                        label: "No Address has been added yet!"),
                    const SizedBox(
                      height: 25,
                    ),
                    addNewAddressWidget(),
                  ],
                )
              : Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListView(
                    children: [
                      const SizedBox(
                        height: 12,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24.0, vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(
                              height: 16,
                            ),

                            addNewAddressWidget(),
                            const SizedBox(
                              height: 20,
                            ),
                            const TitlesTextWidget(
                              label: 'Select billing address',
                              fontSize: 20,
                            ),

                            ///// address container/////
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount:
                                      addressProvider.getAddressess.length,
                                  itemBuilder: (context, idx) {
                                    return ChangeNotifierProvider.value(
                                      value: addressProvider.getAddressess[idx],
                                      child: const AddressWidget(),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget addNewAddressWidget() {
    return Padding(
      padding: const EdgeInsets.all(28.0),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(
              14.0,
            ),
          ),
          onPressed: () async {
            await Navigator.pushNamed(context, BillingAddressScreen.routeName);
          },
          icon: const Icon(Icons.add),
          label: const Text("Add new address"),
        ),
      ),
    );
  }
}
