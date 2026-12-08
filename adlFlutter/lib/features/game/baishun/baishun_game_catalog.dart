import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/api/api_client.dart';

/// Third-party (BAISHUN) H5 game, as returned by GET /api/baishun/games.
class BaishunGame {
  final int gameId;
  final String name;
  final String? previewUrl;
  final bool isMaintenance;

  const BaishunGame({
    required this.gameId,
    required this.name,
    this.previewUrl,
    this.isMaintenance = false,
  });

  factory BaishunGame.fromJson(Map<String, dynamic> j) {
    int toInt(dynamic v) =>
        v is int ? v : (v is num ? v.toInt() : int.tryParse('$v') ?? 0);
    final preview = j['preview_url']?.toString().trim();
    return BaishunGame(
      gameId: toInt(j['game_id']),
      name: (j['name']?.toString().trim().isNotEmpty ?? false)
          ? j['name'].toString().trim()
          : 'Game ${j['game_id']}',
      previewUrl: (preview != null && preview.startsWith('http'))
          ? preview
          : null,
      isMaintenance: toInt(j['is_maintenance']) == 1,
    );
  }
}

/// Loads the enabled catalog from the backend (requires the user's JWT,
/// added by the API client's auth interceptor). No provider credentials
/// are ever present in the app.
final baishunGamesProvider = FutureProvider.autoDispose<List<BaishunGame>>((
  ref,
) async {
  final res = await ApiClient.instance.get<Map<String, dynamic>>(
    'baishun/games',
  );
  final body = res.data;
  if (!res.isSuccess || body == null || body['status'] != true) {
    throw Exception(res.error?.message ?? 'Could not load games');
  }
  final list = body['data'];
  if (list is! List) return const [];
  return list
      .whereType<Map>()
      .map((m) => BaishunGame.fromJson(Map<String, dynamic>.from(m)))
      .toList(growable: false);
});

/// Opens the game catalog as a tall bottom sheet (keeps the user in the room).
Future<void> showBaishunGameCatalog(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => const FractionallySizedBox(
      heightFactor: 0.86,
      child: BaishunGameCatalogView(),
    ),
  );
}

const _bgTop = Color(0xFF2A0A2E);
const _bgBottom = Color(0xFF12041A);
const _gold = Color(0xFFFFD36E);

class BaishunGameCatalogView extends ConsumerWidget {
  const BaishunGameCatalogView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final games = ref.watch(baishunGamesProvider);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgTop, _bgBottom],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 8, 4),
                child: Row(
                  children: [
                    const Icon(Icons.casino_rounded, color: _gold, size: 24),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Game Center',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const _PreviewNotice(),
              Expanded(
                child: games.when(
                  loading: () => const _LoadingGrid(),
                  error: (e, _) => _ErrorState(
                    onRetry: () => ref.invalidate(baishunGamesProvider),
                  ),
                  data: (list) => list.isEmpty
                      ? const _EmptyState()
                      : RefreshIndicator(
                          color: _gold,
                          onRefresh: () async {
                            ref.invalidate(baishunGamesProvider);
                            await ref.read(baishunGamesProvider.future);
                          },
                          child: _GameGrid(games: list),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewNotice extends StatelessWidget {
  const _PreviewNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _gold.withValues(alpha: 0.35)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: _gold, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Preview mode: games can be browsed but not played in this test build.',
              style: TextStyle(color: Colors.white70, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameGrid extends StatelessWidget {
  const _GameGrid({required this.games});
  final List<BaishunGame> games;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final columns = c.maxWidth >= 600 ? 4 : (c.maxWidth >= 380 ? 3 : 2);
        return GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 14,
            crossAxisSpacing: 12,
            childAspectRatio: 0.74,
          ),
          itemCount: games.length,
          itemBuilder: (context, i) => _GameCard(game: games[i]),
        );
      },
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.game});
  final BaishunGame game;

  @override
  Widget build(BuildContext context) {
    final available = !game.isMaintenance;
    return Semantics(
      button: true,
      label: '${game.name}, ${available ? 'preview only' : 'under maintenance'}',
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showGameDetails(context, game),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3B1450), Color(0xFF1C0827)],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _Thumb(url: game.previewUrl, name: game.name),
                        Positioned(
                          top: 6,
                          left: 6,
                          child: _Badge(
                            text: available ? 'PREVIEW' : 'MAINTENANCE',
                            color: available
                                ? const Color(0xFF7C4DFF)
                                : const Color(0xFFB0662B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 2, 8, 10),
                child: Text(
                  game.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.url, required this.name});
  final String? url;
  final String name;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7C4DFF), Color(0xFFE040FB)],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name.characters.first.toUpperCase() : '?',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 34,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
    if (url == null) return fallback;
    return CachedNetworkImage(
      imageUrl: url!,
      fit: BoxFit.cover,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (_, __) => Container(color: Colors.white10),
      errorWidget: (_, __, ___) => fallback,
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

void _showGameDetails(BuildContext context, BaishunGame game) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF1C0827),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: _Thumb(url: game.previewUrl, name: game.name),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        game.isMaintenance
                            ? 'Under maintenance'
                            : 'BAISHUN game · ID ${game.gameId}',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Playing games is disabled in this test build. Game launch, bets, '
              'wallet deductions and payouts stay off until security, provider '
              'authorisation and sandbox testing are complete.',
              style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: null, // launch intentionally disabled
              icon: const Icon(Icons.lock_outline_rounded),
              label: const Text('Play — coming soon'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                disabledBackgroundColor: Colors.white12,
                disabledForegroundColor: Colors.white54,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LoadingGrid extends StatelessWidget {
  const _LoadingGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 14,
        crossAxisSpacing: 12,
        childAspectRatio: 0.74,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.white54, size: 40),
            const SizedBox(height: 12),
            const Text(
              'Could not load games',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Check your connection and try again.',
              style: TextStyle(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: _gold,
                side: const BorderSide(color: _gold),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No games are available right now.',
        style: TextStyle(color: Colors.white60, fontSize: 14),
      ),
    );
  }
}
