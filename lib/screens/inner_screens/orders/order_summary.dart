import 'package:flutter/material.dart';
import '../../../widgets/texts/subtitle_text.dart';

class OrderSummaryWidget extends StatelessWidget {
  const OrderSummaryWidget({
    Key? key,
    required this.subtotal,
  }) : super(key: key);

  final String subtotal;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(
          height: 20,
        ),
        const SubtitlesTextWidget(
          label: 'Order Summary',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(
          height: 16,
        ),
        Row(
          children: [
            const SubtitlesTextWidget(
              label: "Subtotal",
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            const Spacer(),
            const Icon(
              Icons.payments,
              color: Colors.green,
            ),
            const SizedBox(
              width: 8,
            ),
            SubtitlesTextWidget(
              label: double.parse(subtotal).toStringAsFixed(2).toString(),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ],
        ),
        const SizedBox(
          height: 12,
        ),
        Row(
          children: const [
            SubtitlesTextWidget(
              label: 'Tax',
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            Spacer(),
            SubtitlesTextWidget(
              label: '\RM0.00',
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ],
        ),
        const SizedBox(
          height: 12,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.red.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: const [
              Icon(
                Icons.star,
                color: Colors.red,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Subscription (Premium) - Free Shipping',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ),
              Text(
                '\RM0.00',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 16,
        ),
      ],
    );
  }
}
