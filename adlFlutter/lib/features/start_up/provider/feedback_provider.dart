
import 'package:flutter_riverpod/legacy.dart';

import '../controllers/feedback_controller.dart';

final feedbackProvider =
    ChangeNotifierProvider.autoDispose<FeedbackViewModel>((ref) {
  return FeedbackViewModel();
});

