import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
import 'package:grandMastii/features/start_up/models/my_feedback_item.dart';
import 'package:grandMastii/features/start_up/repository/feedback_repository.dart';

enum FeedbackTab { feedback, myFeedback }

class FeedbackViewModel extends ChangeNotifier {
  final FeedbackRepository _feedbackRepository = FeedbackRepository();
  final AuthLocalDataSource _authLocalDataSource = AuthLocalDataSource();

  FeedbackTab _activeTab = FeedbackTab.feedback;
  String? _selectedCategory;
  String _description = '';
  bool _isSubmitting = false;
  bool _isMyFeedbackLoading = false;
  String? _errorMessage;
  List<MyFeedbackItem> _myFeedbacks = const [];

  FeedbackTab get activeTab => _activeTab;
  String? get selectedCategory => _selectedCategory;
  String get description => _description;
  bool get isSubmitting => _isSubmitting;
  bool get isMyFeedbackLoading => _isMyFeedbackLoading;
  String? get errorMessage => _errorMessage;
  List<MyFeedbackItem> get myFeedbacks => _myFeedbacks;

  bool get canSubmit => _description.trim().isNotEmpty && !_isSubmitting;

  void selectTab(FeedbackTab tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    notifyListeners();
    if (tab == FeedbackTab.myFeedback) {
      fetchMyFeedbacks();
    }
  }

  void selectCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void updateDescription(String value) {
    _description = value;
    notifyListeners();
  }

  Future<void> submitFeedback() async {
    if (!canSubmit) return;
    final submittedMessage = _description.trim();

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authLocalDataSource.getCurrentUser();
      if (user == null) {
        _errorMessage = 'User not found. Please login again.';
        return;
      }

      final response = await _feedbackRepository.submitFeedback(
        userId: user.id,
        message: _description,
      );

      if (response.isSuccess) {
        _description = '';
        _activeTab = FeedbackTab.myFeedback;

        // Show new feedback instantly in list, then sync from server.
        final nowIso = DateTime.now().toIso8601String();
        final optimisticItem = MyFeedbackItem(
          id: 0,
          userId: user.id,
          type: 'feedback',
          message: submittedMessage,
          image: null,
          adminReply: null,
          status: 'pending',
          createdAt: nowIso,
          updatedAt: nowIso,
        );
        _myFeedbacks = [optimisticItem, ..._myFeedbacks];
        notifyListeners();

        unawaited(fetchMyFeedbacks(showLoader: false));
      } else {
        _errorMessage = response.error?.message ?? 'Failed to submit feedback';
      }
    } catch (e) {
      _errorMessage = 'Failed to submit feedback: ${e.toString()}';
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> fetchMyFeedbacks({bool showLoader = true}) async {
    if (showLoader) {
      _isMyFeedbackLoading = true;
      notifyListeners();
    }

    try {
      final user = await _authLocalDataSource.getCurrentUser();
      if (user == null) {
        _errorMessage = 'User not found. Please login again.';
        return;
      }

      final response = await _feedbackRepository.getMyFeedbacks(
        userId: user.id,
      );
      if (response.isSuccess) {
        _myFeedbacks = response.data ?? const [];
        _errorMessage = null;
      } else {
        _errorMessage =
            response.error?.message ?? 'Failed to fetch feedback list';
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch feedback list: ${e.toString()}';
    } finally {
      _isMyFeedbackLoading = false;
      notifyListeners();
    }
  }
}
