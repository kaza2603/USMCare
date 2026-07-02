import 'package:flutter/material.dart';
import '../services/utils.dart';
import 'texts/title_text.dart';

class PaymentMethodCart extends StatelessWidget {
  const PaymentMethodCart({
    Key? key,
    required this.title,
    required this.leadingIcon,
    required this.function,
    required this.isChosen,
  }) : super(key: key);

  final String title;
  final IconData leadingIcon;
  final Function function;
  final bool isChosen;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16.0),
      onTap: () {
        function();
      },
      child: Container(
        decoration: BoxDecoration(
          border: isChosen ? Border.all(color: Utils(context).color) : null,
          borderRadius: BorderRadius.circular(16.0),
          color: Theme.of(context)
              .colorScheme
              .primaryContainer
              .withOpacity(isChosen ? 0.4 : 0.1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              TitlesTextWidget(
                label: title,
                fontSize: 16,
              ),
              const SizedBox(
                height: 3,
              ),
              Icon(
                leadingIcon,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
