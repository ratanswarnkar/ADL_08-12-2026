import 'package:grandMastii/features/chat/models/paginatioin_info_model.dart';

import '../data_source/chat_remote_data_source.dart';
import 'chat_message.dart';
import 'gap_info_model.dart';

/// Message page with pagination and gap detection info
class MessagePage {
  final List<ChatMessage> messages;
  final PaginationInfo? pagination;
  final bool hasGap;
  final GapInfo? gapInfo;

  MessagePage({
    required this.messages,
    this.pagination,
    this.hasGap = false,
    this.gapInfo,
  });

  bool get hasMoreMessages => pagination?.hasMore ?? false;
  int? get oldestSequence => pagination?.oldestSequence;
  int? get newestSequence => pagination?.newestSequence;
}