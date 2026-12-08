import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/e-commerce/provider/review_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

class ReviewSubmissionResult {
  final int rating;
  final String review;

  const ReviewSubmissionResult({required this.rating, required this.review});
}

class RatingReviewBottomSheet extends ConsumerStatefulWidget {
  const RatingReviewBottomSheet({
    super.key,
    required this.productId,
    required this.userId,
    required this.productName,
  });

  final int productId;
  final int userId;
  final String productName;

  static Future<ReviewSubmissionResult?> show(
    BuildContext context, {
    required int productId,
    required int userId,
    required String productName,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RatingReviewBottomSheet(
        productId: productId,
        userId: userId,
        productName: productName,
      ),
    );
  }

  @override
  ConsumerState<RatingReviewBottomSheet> createState() =>
      _RatingReviewBottomSheetState();
}

class _RatingReviewBottomSheetState
    extends ConsumerState<RatingReviewBottomSheet> {
  int _selectedRating = 0;
  final TextEditingController _reviewController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  static const _labels = ['', 'Terrible', 'Bad', 'Okay', 'Good', 'Excellent'];
  static const _starColor = Color(0xFFFF9F00);
  static const _primaryPink = Color(0xFFFF1493);

  @override
  void dispose() {
    _reviewController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedRating == 0) {
      _showSnack('Please select a star rating');
      return;
    }
    final reviewText = _reviewController.text.trim();

    await ref
        .read(reviewControllerProvider.notifier)
        .submit(
          productId: widget.productId,
          userId: widget.userId,
          rating: _selectedRating,
          review: reviewText,
        );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AppText(msg, fontSize: 13, color: Colors.white),
        backgroundColor: Colors.black87,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // React to provider state changes
    ref.listen<ReviewState>(reviewControllerProvider, (prev, next) {
      if (next.isSuccess) {
        Navigator.of(context).pop(
          ReviewSubmissionResult(
            rating: _selectedRating,
            review: _reviewController.text.trim(),
          ),
        );
        ref.read(reviewControllerProvider.notifier).reset();
      }
      if (next.isError && next.errorMessage != null) {
        _showSnack(next.errorMessage!);
        ref.read(reviewControllerProvider.notifier).reset();
      }
    });

    final reviewState = ref.watch(reviewControllerProvider);
    final isLoading = reviewState.isLoading;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return GestureDetector(
      // dismiss keyboard on tap outside text field
      onTap: () => FocusScope.of(context).unfocus(),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomPadding),
        child: SingleChildScrollView(
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── drag handle ─────────────────────────────────────────────
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ── title ───────────────────────────────────────────────────
                const AppText(
                  'Rate & Review',
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
                const SizedBox(height: 4),
                AppText(
                  widget.productName,
                  fontSize: 13,
                  color: Colors.black54,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 20),

                // ── star row ────────────────────────────────────────────────
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(5, (i) {
                      final starIndex = i + 1;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedRating = starIndex),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Icon(
                            starIndex <= _selectedRating
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: 44,
                            color: starIndex <= _selectedRating
                                ? _starColor
                                : Colors.grey.shade400,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 6),

                // ── rating label ────────────────────────────────────────────
                Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _selectedRating > 0
                        ? AppText(
                            _labels[_selectedRating],
                            key: ValueKey(_selectedRating),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _starColor,
                          )
                        : AppText(
                            'Tap a star to rate',
                            key: const ValueKey(0),
                            fontSize: 13,
                            color: Colors.black38,
                          ),
                  ),
                ),
                const SizedBox(height: 20),

                // ── review text field ───────────────────────────────────────
                TextField(
                  controller: _reviewController,
                  focusNode: _focusNode,
                  maxLines: 4,
                  maxLength: 500,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Write your review here (optional)...',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF8F8F8),
                    contentPadding: const EdgeInsets.all(14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: _primaryPink,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ── confirm button ──────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryPink,
                      disabledBackgroundColor: Colors.grey.shade300,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const AppText(
                            'Confirm',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
