import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/voice_party/models/user_gift_history_item.dart';
import 'package:grandMastii/features/voice_party/repository/user_gift_history_repository.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:intl/intl.dart';

enum _HistoryTab { income, expenses }

class _FilterOption {
  const _FilterOption({required this.label, required this.value});

  final String label;
  final String value;
}

const _filters = [
  _FilterOption(label: 'All', value: 'all'),
  _FilterOption(label: 'Daily', value: 'daily'),
  _FilterOption(label: 'Weekly', value: 'weekly'),
  _FilterOption(label: 'Monthly', value: 'monthly'),
];

const _tabGold = Color(0xFFFFC107);

class UserDetailedHistory extends ConsumerStatefulWidget {
  const UserDetailedHistory({super.key});

  @override
  ConsumerState<UserDetailedHistory> createState() =>
      _UserDetailedHistoryState();
}

class _UserDetailedHistoryState extends ConsumerState<UserDetailedHistory> {
  final _repository = UserGiftHistoryRepository();
  final _scrollController = ScrollController();

  _HistoryTab _tab = _HistoryTab.income;
  _FilterOption _filter = _filters.first;

  final List<UserGiftHistoryItem> _items = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  int _offset = 0;
  String? _errorMessage;

  static const _pageSize = 20;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _loadHistory(reset: true),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMore || _isLoading || _isLoadingMore) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 120) {
      _loadHistory(reset: false);
    }
  }

  int get _historyType => _tab == _HistoryTab.income ? 1 : 2;

  Future<void> _loadHistory({required bool reset}) async {
    if (_isLoading || _isLoadingMore) return;

    final user = await ref.read(localUserProvider.future);
    if (user == null) {
      setState(() {
        _errorMessage = 'Please login to view history';
        _isLoading = false;
        _isLoadingMore = false;
      });
      return;
    }

    if (reset) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _offset = 0;
        _hasMore = false;
      });
    } else {
      setState(() => _isLoadingMore = true);
    }

    final response = await _repository.fetchGiftHistory(
      userId: user.id,
      type: _historyType,
      filter: _filter.value,
      limit: _pageSize,
      offset: reset ? 0 : _offset,
    );

    if (!mounted) return;

    if (response.isSuccess && response.data != null) {
      final data = response.data!;
      setState(() {
        if (reset) {
          _items
            ..clear()
            ..addAll(data.history);
        } else {
          _items.addAll(data.history);
        }
        _offset = data.offset + data.history.length;
        _hasMore = data.hasMore;
        _isLoading = false;
        _isLoadingMore = false;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        _errorMessage =
            response.error?.message ?? 'Failed to load gift history';
        if (reset) _items.clear();
      });
    }
  }

  void _onTabChanged(_HistoryTab tab) {
    if (_tab == tab) return;
    setState(() => _tab = tab);
    _loadHistory(reset: true);
  }

  void _onFilterChanged(_FilterOption? option) {
    if (option == null || option.value == _filter.value) return;
    setState(() => _filter = option);
    _loadHistory(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    final typeLabel = _tab == _HistoryTab.income
        ? 'Income type'
        : 'Expenses type';

    return Scaffold(
      backgroundColor: AppColor.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.xs,
                right: AppSpacing.md,
              ),
              child: Row(
                children: [
                  const AppBarBackButton(),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _tabButton('Income', _HistoryTab.income),
                        AppSpacing.sizedBoxLg,
                        _tabButton('Expenses', _HistoryTab.expenses),
                      ],
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  AppText(
                    typeLabel,
                    style: TextStyles.caption(context).copyWith(
                      color: AppColor.textOnWhite.withValues(alpha: 0.55),
                    ),
                  ),
                  const Spacer(),
                  _FilterDropdown(value: _filter, onChanged: _onFilterChanged),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String label, _HistoryTab tab) {
    final selected = _tab == tab;
    return GestureDetector(
      onTap: () => _onTabChanged(tab),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(
            label,
            style: TextStyles.body(context).copyWith(
              color: selected
                  ? _tabGold
                  : AppColor.textOnWhite.withValues(alpha: 0.45),
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          AppSpacing.sizedBoxXs,
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 2,
            width: selected ? 36 : 0,
            decoration: BoxDecoration(
              color: _tabGold,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(_errorMessage!, textAlign: TextAlign.center),
              AppSpacing.sizedBoxMd,
              ElevatedButton(
                onPressed: () => _loadHistory(reset: true),
                child: const AppText('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_items.isEmpty) {
      return Center(
        child: AppText(
          'No history found',
          style: TextStyles.body(
            context,
          ).copyWith(color: AppColor.textOnWhite.withValues(alpha: 0.5)),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadHistory(reset: true),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          top: AppSpacing.sm,
          bottom: AppSpacing.bottomPad(context),
        ),
        itemCount: _items.length + (_isLoadingMore ? 1 : 0),
        separatorBuilder: (_, __) =>
            const Divider(height: 1, color: Color(0xFFF0F0F0)),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          }
          return _HistoryListTile(
            item: _items[index],
            isIncome: _tab == _HistoryTab.income,
          );
        },
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({required this.value, required this.onChanged});

  final _FilterOption value;
  final ValueChanged<_FilterOption?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<_FilterOption>(
        value: value,
        isDense: true,
        icon: Icon(
          Icons.unfold_more,
          size: 18,
          color: AppColor.textOnWhite.withValues(alpha: 0.45),
        ),
        style: TextStyles.body(context).copyWith(color: AppColor.textOnWhite),
        items: _filters
            .map(
              (f) => DropdownMenuItem<_FilterOption>(
                value: f,
                child: AppText(f.label),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class _HistoryListTile extends StatelessWidget {
  const _HistoryListTile({required this.item, required this.isIncome});

  final UserGiftHistoryItem item;
  final bool isIncome;

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final amount = item.coinValue > 0 ? item.coinValue : item.diamondsUsed;
    final prefix = isIncome ? '+' : '-';

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  children: [
                    CachedCircleAvatar(
                      imageUrl: item.senderImage,
                      radius: AspectSize.scale(context, 14),
                    ),
                    AppSpacing.sizedBoxSm,
                    Flexible(
                      child: RichText(
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: TextStyles.body(
                            context,
                          ).copyWith(color: AppColor.textOnWhite, fontSize: 15),
                          children: [
                            TextSpan(
                              text: item.senderName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(text: ' sent '),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: CachedImage(
                                  imageUrl: item.giftImage,
                                  width: 22,
                                  height: 22,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const TextSpan(text: ' x 1'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.sizedBoxSm,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText(
                    '$prefix $amount',
                    style: TextStyles.body(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColor.textOnWhite,
                    ),
                  ),
                  AppSpacing.sizedBoxXs,
                  Image.asset(Graphics.diamondIcon, width: 16, height: 16),
                ],
              ),
            ],
          ),
          AppSpacing.sizedBoxSm,
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: const [
              _StaticTag(icon: Icons.home_outlined, label: 'Same room'),
              _StaticTag(
                icon: Icons.mic_none_rounded,
                label: 'Gift receiver is on mic',
              ),
            ],
          ),
          AppSpacing.sizedBoxSm,
          AppText(
            _formatDate(item.createdAt),
            style: TextStyles.caption(context).copyWith(
              color: AppColor.textOnWhite.withValues(alpha: 0.4),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _StaticTag extends StatelessWidget {
  const _StaticTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: const Color(0xFF43A047)),
          const SizedBox(width: 4),
          AppText(
            label,
            style: TextStyles.caption2(context).copyWith(
              color: const Color(0xFF43A047),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
