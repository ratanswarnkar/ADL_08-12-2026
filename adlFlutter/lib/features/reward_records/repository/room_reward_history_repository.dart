import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/room_reward_history_data_source.dart';
import '../models/room_reward_history_response.dart';

class RoomRewardHistoryRepository {
  final RoomRewardHistoryDataSource _dataSource = RoomRewardHistoryDataSource();

  /// Fetch room reward history
  Future<ApiResponse<RoomRewardHistoryResponse>> getRoomRewardHistory(
    int roomId,
  ) async {
    return _dataSource.getRoomRewardHistory(roomId);
  }
}
