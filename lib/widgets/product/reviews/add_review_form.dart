import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:provider/provider.dart';

import '../../../loading_manager.dart';
import '../../../providers/products_provider.dart';
import '../../../providers/user_provider.dart';
import '../../../services/global_method.dart';

class RatingDialog extends StatefulWidget {
  const RatingDialog({
    super.key,
    required this.productId,
    this.initialRating = 4,
    this.userComment = "",
  });
  final String productId;
  final String userComment;
  final double initialRating;
  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  late TextEditingController editingController;
  double _rating = 0;
  final bool _isLoading = false;
  @override
  void initState() {
    editingController = TextEditingController(text: widget.userComment);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final productsProvider = Provider.of<ProductsProvider>(context);

    return LoadingManager(
      isLoading: _isLoading,
      child: AlertDialog(
        title: const Text('Add Rating'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RatingBar.builder(
              initialRating: widget.initialRating,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: false,
              itemCount: 5,
              itemSize: 40,
              itemBuilder: (context, _) => const Icon(
                Icons.star,
                color: Colors.amber,
              ),
              onRatingUpdate: (rating) {
                setState(() {
                  _rating = rating;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: editingController,
              decoration: const InputDecoration(
                hintText: 'Add comment (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await postReview(
                productsProvider: productsProvider,
                userProvider: userProvider,
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  Future<void> postReview({
    required ProductsProvider productsProvider,
    required UserProvider userProvider,
  }) async {
    try {
      // setState(() {
      //   _isLoading = true;
      // });
      await productsProvider.submitRating(
        ratingValue:
            _rating == 0 ? widget.initialRating.toInt() : _rating.toInt(),
        comment: editingController.text,
        productId: widget.productId,
        userImage: userProvider.getUserModel!.userImage,
        userName: userProvider.getUserModel!.userName,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      GlobalMethods.warningOrErrorDialog(
        subtitle: error.toString(),
        context: context,
        isError: true,
        fct: () {},
      );
      rethrow;
    } finally {
      // setState(() {
      //   _isLoading = false;
      // });
    }
  }
}
