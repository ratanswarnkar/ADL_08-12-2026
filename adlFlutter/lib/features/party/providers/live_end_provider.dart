import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_config.dart';
import '../models/live_end_responce.dart';

final liveEndProvider =
    AsyncNotifierProvider<LiveEndNotifier, LiveEndResponse?>(() {
      return LiveEndNotifier();
    });
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

class LiveEndNotifier extends AsyncNotifier<LiveEndResponse?> {
  @override
  Future<LiveEndResponse?> build() async {
    return null; // Initial state null rahegi
  }

  Future<LiveEndResponse?> endLive(int liveId) async {
    state = const AsyncValue.loading();

    try {
      // ApiClient se call kar rahe hain ApiConfig ka endpoint use karke
      final response = await ref
          .read(apiClientProvider)
          .post(ApiConfig.endLive, data: {'liveId': liveId});
      final endResponse = LiveEndResponse.fromJson(response.data);

      state = AsyncValue.data(endResponse);
      return endResponse;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return null;
    }
  }
}
