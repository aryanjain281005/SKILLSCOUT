import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/helpers.dart';
import '../../services/review_service.dart';

/// Review Screen - Submit review after booking completion
class ReviewScreen extends StatefulWidget {
  final String serviceId;
  final String bookingId;
  final String providerId;

  const ReviewScreen({
    super.key,
    required this.serviceId,
    required this.bookingId,
    required this.providerId,
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _commentController = TextEditingController();
  int _rating = 5;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_rating == 0) {
      UIUtils.showError(context, 'Please select a rating');
      return;
    }

    setState(() => _isSubmitting = true);

    final reviewService = ReviewService();
    try {
      await reviewService.createReview(
        bookingId: widget.bookingId,
        providerId: widget.providerId,
        rating: _rating,
        comment: _commentController.text.trim().isEmpty 
            ? '' 
            : _commentController.text.trim(),
      );

      if (!mounted) return;
      UIUtils.showSuccess(context, 'Thank you for your review!');
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      UIUtils.showError(context, 'Failed to submit review');
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave a Review'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Text(
                'Rate your experience',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn().slideY(begin: 0.2, end: 0),
              
              const SizedBox(height: 8),
              
              Text(
                'Your feedback helps other clients make informed decisions',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 100.ms),
              
              const SizedBox(height: 40),
              
              // Star Rating
              Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(5, (index) {
                      return GestureDetector(
                        onTap: () => setState(() => _rating = index + 1),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            index < _rating ? Icons.star : Icons.star_border,
                            size: 48,
                            color: index < _rating
                                ? Colors.amber
                                : Colors.grey.shade300,
                          ),
                        ),
                      );
                    }),
                  ),
                ).animate().scale(delay: 200.ms, duration: 500.ms, curve: Curves.easeOutBack),
              ),
              
              const SizedBox(height: 16),
              
              // Rating Text
              Center(
                child: Text(
                  _ratingText,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ).animate().fadeIn(delay: 300.ms),
              ),
              
              const SizedBox(height: 40),
              
              // Comment Field
              TextField(
                controller: _commentController,
                decoration: const InputDecoration(
                  labelText: 'Share your experience (Optional)',
                  hintText: 'Tell us what you liked or what could be improved...',
                  prefixIcon: Icon(Icons.comment_outlined),
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),
              
              const SizedBox(height: 32),
              
              // Submit Button
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitReview,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Submit Review'),
                ),
              ).animate().fadeIn(delay: 500.ms).scale(delay: 500.ms),
              
              const SizedBox(height: 16),
              
              // Skip Button
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Maybe Later'),
              ).animate().fadeIn(delay: 600.ms),
            ],
          ),
        ),
      ),
    );
  }

  String get _ratingText {
    switch (_rating) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      case 5:
        return 'Excellent';
      default:
        return 'Select rating';
    }
  }
}
