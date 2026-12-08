import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/test_remote_data_source.dart';
import '../data_source/test_local_data_source.dart';
import '../models/question.dart';

class TestRepository {
  final TestRemoteDataSource _remoteDataSource = TestRemoteDataSource();
  final TestLocalDataSource _localDataSource = TestLocalDataSource();

  /// Fetch test with questions from API
  Future<ApiResponse<TestWithQuestions>> fetchTest(int testId) async {
    print('[TestRepository] fetchTest() called for testId: $testId');

    try {
      final response = await _remoteDataSource.getTest(testId);

      if (response.isSuccess && response.data != null) {
        print('[TestRepository] Test data fetched successfully');
        return response;
      } else {
        print('[TestRepository] Failed to fetch test: ${response.error?.message}');
        return response;
      }
    } catch (e) {
      print('[TestRepository] Error fetching test: $e');
      return ApiResponse.error(
        ApiError.networkError('Failed to fetch test: $e'),
      );
    }
  }

  /// Submit test answers
  Future<ApiResponse<TestSubmitResponse>> submitTest(TestSubmitRequest request) async {
    print('[TestRepository] submitTest() called for testId: ${request.testId}');

    try {
      // First check if user has already taken this test
      // final hasTaken = await _localDataSource.hasUserTakenTest(request.userId, request.testId);
      // if (hasTaken) {
      //   return ApiResponse.error(
      //     ApiError.clientError('You have already taken this test'),
      //   );
      // }

      final response = await _remoteDataSource.submitTest(request);

      if (response.isSuccess && response.data != null && response.data!.result != null) {
        // Save result to local database
        final testResult = TestResultHistory(
          id: DateTime.now().millisecondsSinceEpoch, // Use timestamp as ID
          userId: request.userId,
          testId: request.testId,
          resultLabel: null,
          resultData: response.data!.result!,
          createdAt: DateTime.now().toIso8601String(),
          title: 'Test Result', // We can enhance this later to get actual test title
          description: 'Test completed successfully',
          image: 'default_test.png', // Default image
        );

        await _localDataSource.saveTestResult(request.userId, testResult);

        // After successful submission, fetch latest results and analytics from API
        try {
          print('[TestRepository] Fetching latest results and analytics after test submission...');
          final latestResultsResponse = await _remoteDataSource.getTestResults(request.userId);

          if (latestResultsResponse.isSuccess && latestResultsResponse.data != null) {
            // Sync local results with latest server data (includes the newly submitted test)
            await _syncResultsWithServer(request.userId, latestResultsResponse.data!.resultList);

            // Update analytics if available
            if (latestResultsResponse.data!.finalAnalytics != null) {
              try {
                await _localDataSource.saveFinalAnalytics(request.userId, latestResultsResponse.data!.finalAnalytics!);
                print('[TestRepository] Analytics updated with latest data after test submission');
              } catch (analyticsError) {
                print('[TestRepository] Failed to update analytics after submission: $analyticsError');
                // Continue - don't fail the submission
              }
            }

            print('[TestRepository] Local database fully synchronized with latest API data');
          } else {
            print('[TestRepository] Failed to sync latest results: ${latestResultsResponse.error?.message}');
          }
        } catch (fetchError) {
          print('[TestRepository] Error syncing latest results: $fetchError');
          // Continue - don't fail the submission due to sync error
        }

        print('[TestRepository] Test submitted successfully and local data synchronized');
        return response;
      } else {
        print('[TestRepository] Failed to submit test: ${response.error?.message}');
        return response;
      }
    } catch (e) {
      print('[TestRepository] Error submitting test: $e');
      return ApiResponse.error(
        ApiError.networkError('Failed to submit test: $e'),
      );
    }
  }

  /// Get test results for a user (local-first caching strategy)
  Future<ApiResponse<TestResultsResponse>> getTestResults(int userId) async {
    print('[TestRepository] getTestResults() called for userId: $userId');

    try {
      // First, try to get results from local database
      final localResults = await _localDataSource.getTestResults(userId);

      if (localResults.isNotEmpty) {
        print('[TestRepository] Found ${localResults.length} results in local database');
        return ApiResponse.success(
          TestResultsResponse(
            status: true,
            message: 'Results loaded from local cache',
            resultList: localResults,
          ),
        );
      }

      // If no local data, fetch from API
      print('[TestRepository] No local data found, fetching from API...');
      final response = await _remoteDataSource.getTestResults(userId);

      if (response.isSuccess && response.data != null) {
        // Sync local database with server data
        await _syncResultsWithServer(userId, response.data!.resultList);

        // Save final analytics if available
        if (response.data!.finalAnalytics != null) {
          try {
            await _localDataSource.saveFinalAnalytics(userId, response.data!.finalAnalytics!);
          } catch (e) {
            print('[TestRepository] Failed to save analytics locally: $e');
            // Continue without analytics - don't fail the whole operation
          }
        }

        print('[TestRepository] Test results fetched from API and cached locally');
        return response;
      } else {
        print('[TestRepository] Failed to fetch test results: ${response.error?.message}');
        return response;
      }
    } catch (e) {
      print('[TestRepository] Error fetching test results: $e');
      return ApiResponse.error(
        ApiError.networkError('Failed to fetch test results: $e'),
      );
    }
  }

  /// Sync local results with server data (handles deletions, updates, and additions)
  Future<void> _syncResultsWithServer(int userId, List<TestResultHistory> serverResults) async {
    try {
      // Get current local results
      final localResults = await _localDataSource.getTestResults(userId);

      // Create sets of test IDs for comparison
      final serverTestIds = serverResults.map((r) => r.testId).toSet();
      final localTestIds = localResults.map((r) => r.testId).toSet();

      // Find test IDs that exist locally but not on server (deleted from server)
      final deletedTestIds = localTestIds.difference(serverTestIds);

      // Delete locally stored results that were removed from server
      if (deletedTestIds.isNotEmpty) {
        print('[TestRepository] Removing ${deletedTestIds.length} deleted results from local storage');
        for (final testId in deletedTestIds) {
          await _localDataSource.deleteTestResult(userId, testId);
        }
      }

      // Save/update server results (this will handle updates and additions)
      await _localDataSource.saveTestResults(userId, serverResults);

      print('[TestRepository] Local database synchronized: ${deletedTestIds.length} deleted, ${serverResults.length} synced');

    } catch (e) {
      print('[TestRepository] Error syncing results with server: $e');
      // Fallback to just saving server results if sync fails
      await _localDataSource.saveTestResults(userId, serverResults);
    }
  }

  /// Check if a user has already taken a specific test
  Future<bool> hasUserTakenTest(int userId, int testId) async {
    print('[TestRepository] Checking if user $userId has taken test $testId');
    return await _localDataSource.hasUserTakenTest(userId, testId);
  }

  /// Clear local test results for a user (useful for logout or data refresh)
  Future<void> clearLocalResults(int userId) async {
    print('[TestRepository] Clearing local results for user $userId');
    await _localDataSource.clearUserResults(userId);
  }
}