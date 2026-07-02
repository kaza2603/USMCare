import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';

import '../models/address_model.dart';
import '../providers/address_provider.dart';
import '../screens/inner_screens/address_form.dart';
import '../services/assets_manager.dart';
import '../services/utils.dart';
import 'texts/subtitle_text.dart';

class AddressWidget extends StatelessWidget {
  const AddressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final addressProvider = Provider.of<AddressProvider>(context);
    final addressModel = Provider.of<AddressModel>(context);

    return GestureDetector(
      onTap: () {
        addressProvider.setChosenAddress(addressModel: addressModel);
        Fluttertoast.showToast(msg: "Address selected");
        Navigator.pop(context);
      },
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                IconlyLight.home,
                size: 20,
                color: Utils(context).color,
              ),
              const SizedBox(
                width: 8,
              ),
              SubtitlesTextWidget(
                label: addressModel.addressTitle,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              const Spacer(),
              Column(
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(
                        builder: (context) {
                          return BillingAddressScreen(
                            addressModel: addressModel,
                          );
                        },
                      ));
                    },
                    child: const Icon(Icons.edit),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(
            height: 8,
          ),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SubtitlesTextWidget(
                    label: addressModel.city,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  SubtitlesTextWidget(
                    label: addressModel.zipCode,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ],
              ),
              const Spacer(),
              Image.asset(
                AssetsManager.mapRounded,
                height: 60,
              ),
            ],
          ),
          const SizedBox(
            height: 25,
          ),
        ],
      ),
    );
  }
}
