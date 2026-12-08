import 'package:flutter/material.dart';

/// Paginated list view with automatic loading
/// Handles pagination, loading states, and errors
class PaginatedListView<T> extends StatefulWidget {
  final Future<List<T>> Function(int page, int pageSize) loadData;
  final Widget Function(BuildContext, T, int) itemBuilder;
  final int pageSize;
  final EdgeInsets? padding;
  final ScrollPhysics? physics;
  final Widget? emptyWidget;
  final Widget? loadingWidget;
  final Widget? errorWidget;
  final Widget? separator;
  final bool shrinkWrap;

  const PaginatedListView({
    super.key,
    required this.loadData,
    required this.itemBuilder,
    this.pageSize = 20,
    this.padding,
    this.physics,
    this.emptyWidget,
    this.loadingWidget,
    this.errorWidget,
    this.separator,
    this.shrinkWrap = false,
  });

  @override
  State<PaginatedListView<T>> createState() => _PaginatedListViewState<T>();
}

class _PaginatedListViewState<T> extends State<PaginatedListView<T>> {
  final List<T> _items = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 0;
  String? _error;
  bool _isInitialLoad = true;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final newItems = await widget.loadData(_currentPage, widget.pageSize);
      
      if (mounted) {
        setState(() {
          if (newItems.length < widget.pageSize) {
            _hasMore = false;
          }
          _items.addAll(newItems);
          _currentPage++;
          _isLoading = false;
          _isInitialLoad = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
          _isInitialLoad = false;
        });
      }
    }
  }

  Future<void> _retry() async {
    setState(() {
      _error = null;
      _currentPage = 0;
      _items.clear();
      _hasMore = true;
    });
    await _loadMore();
  }

  @override
  Widget build(BuildContext context) {
    // Initial loading
    if (_isInitialLoad && _isLoading) {
      return widget.loadingWidget ?? 
        const Center(
          child: Padding(
            padding: EdgeInsets.all(32.0),
            child: CircularProgressIndicator(),
          ),
        );
    }

    // Error state (only if no items loaded)
    if (_error != null && _items.isEmpty) {
      return widget.errorWidget ?? 
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              Text('Error: $_error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _retry,
                child: const Text('Retry'),
              ),
            ],
          ),
        );
    }

    // Empty state
    if (_items.isEmpty && !_isLoading) {
      return widget.emptyWidget ?? 
        const Center(
          child: Padding(
            padding: EdgeInsets.all(32.0),
            child: Text('No items found'),
          ),
        );
    }

    // List with items
    return ListView.separated(
      padding: widget.padding,
      physics: widget.physics,
      shrinkWrap: widget.shrinkWrap,
      itemCount: _items.length + (_hasMore ? 1 : 0),
      separatorBuilder: widget.separator != null
          ? (context, index) => widget.separator!
          : (context, index) => const SizedBox.shrink(),
      itemBuilder: (context, index) {
        if (index == _items.length) {
          // Load more trigger
          if (!_isLoading) {
            _loadMore();
          }
          return widget.loadingWidget ?? 
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            );
        }
        return widget.itemBuilder(context, _items[index], index);
      },
    );
  }
}

