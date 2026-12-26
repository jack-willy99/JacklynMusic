import 'dart:async';
import 'dart:ui';

import 'package:audio_service/audio_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/extensions/l10n.dart';
import 'package:musify/main.dart';
import 'package:musify/models/position_data.dart';
import 'package:musify/services/common_services.dart';
import 'package:musify/services/local_files_service.dart';
import 'package:musify/services/playlist_download_service.dart';
import 'package:musify/services/router_service.dart';
import 'package:musify/services/settings_manager.dart';
import 'package:musify/utilities/flutter_toast.dart';
import 'package:musify/utilities/formatter.dart';
import 'package:musify/utilities/mediaitem.dart';
import 'package:musify/utilities/playlist_dialogs.dart';
import 'package:musify/widgets/no_artwork_cube.dart';
import 'package:musify/widgets/now_playing/synced_lyrics_view.dart';

class NowPlayingPage extends StatefulWidget {
  const NowPlayingPage({super.key});

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage> {
  bool _showLyrics = false;
  final ValueNotifier<bool> _likeNotifier = ValueNotifier(false);
  final ValueNotifier<bool> _offlineNotifier = ValueNotifier(false);
  String? _lastAudioId;
  bool _isDragging = false;
  double _dragValue = 0;

  @override
  void initState() {
    super.initState();
    userLikedSongsList.addListener(_syncLike);
    userOfflineSongs.addListener(_syncOffline);
  }

  @override
  void dispose() {
    userLikedSongsList.removeListener(_syncLike);
    userOfflineSongs.removeListener(_syncOffline);
    _likeNotifier.dispose();
    _offlineNotifier.dispose();
    super.dispose();
  }

  void _syncLike() {
    _likeNotifier.value = isSongAlreadyLiked(_lastAudioId);
  }

  void _syncOffline() {
    _offlineNotifier.value = isSongAlreadyOffline(_lastAudioId);
  }

  void _syncForSong(MediaItem? item) {
    final id = item?.extras?['ytid']?.toString();
    if (id == _lastAudioId) return;
    _lastAudioId = id;
    _likeNotifier.value = isSongAlreadyLiked(id);
    _offlineNotifier.value = isSongAlreadyOffline(id);
  }

  void _showQueueSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => const _CustomQueueSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<MediaItem?>(
      stream: audioHandler.mediaItem,
      builder: (context, mediaSnap) {
        final item = mediaSnap.data;
        _syncForSong(item);

        final title = item?.title ?? 'Unknown';
        final artist = item?.artist ?? '';
        final artwork = item?.artUri?.toString();

        return StreamBuilder<PlaybackState>(
          stream: audioHandler.playbackState,
          builder: (context, stateSnap) {
            final state = stateSnap.data;
            final playing = state?.playing ?? false;
            final position = state?.updatePosition ?? Duration.zero;
            final duration = item?.duration ?? Duration.zero;

            return Scaffold(
              backgroundColor: const Color(0xFF0A0A0F),
              body: Stack(
                fit: StackFit.expand,
                children: [
                  if (artwork != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ImageFiltered(
                          imageFilter: ImageFilter.blur(
                            sigmaX: _showLyrics ? 45 : 35,
                            sigmaY: _showLyrics ? 45 : 35,
                          ),
                          child: CachedNetworkImage(
                            imageUrl: artwork,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: _showLyrics
                                ? [
                                    Colors.black.withValues(alpha: 0.55),
                                    Colors.black.withValues(alpha: 0.78),
                                    const Color(0xFF0A0A0F)
                                        .withValues(alpha: 0.92),
                                  ]
                                : [
                                    Colors.black.withValues(alpha: 0.10),
                                    Colors.black.withValues(alpha: 0.80),
                                    const Color(0xFF0A0A0F),
                                  ],
                            stops: const [0.0, 0.55, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: _showLyrics
                        ? _buildLyricsMode(
                            context,
                            item,
                            title,
                            artist,
                            artwork,
                          )
                        : _buildNormalMode(
                            context,
                            item,
                            title,
                            artist,
                            artwork,
                            position,
                            duration,
                            playing,
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildNormalMode(
    BuildContext context,
    MediaItem? item,
    String title,
    String artist,
    String? artwork,
    Duration position,
    Duration duration,
    bool playing,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final artSize = (width - 56).clamp(180.0, 360.0);
    final maxMs = duration.inMilliseconds > 0
        ? duration.inMilliseconds.toDouble()
        : 1.0;
    final sliderValue = _isDragging
        ? _dragValue
        : position.inMilliseconds.clamp(0, maxMs.toInt()).toDouble();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(
                  FluentIcons.chevron_down_24_regular,
                  color: Colors.white,
                ),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(
                  FluentIcons.more_vertical_24_regular,
                  color: Colors.white,
                ),
                onPressed: () => _showSongMenu(context, item),
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: SizedBox(
                              width: artSize,
                              height: artSize,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: artwork != null
                                    ? CachedNetworkImage(
                                        imageUrl: artwork,
                                        fit: BoxFit.cover,
                                        errorWidget: (_, __, ___) =>
                                            const NullArtworkWidget(
                                          iconSize: 60,
                                        ),
                                      )
                                    : const NullArtworkWidget(iconSize: 60),
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 21,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        artist,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ValueListenableBuilder<bool>(
                                  valueListenable: _likeNotifier,
                                  builder: (_, isLiked, __) => IconButton(
                                    icon: Icon(
                                      isLiked
                                          ? FluentIcons.heart_24_filled
                                          : FluentIcons.heart_24_regular,
                                      color: Colors.white,
                                      size: 26,
                                    ),
                                    onPressed: () => _toggleLike(item),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: _LyricPreview(item: item),
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              children: [
                                SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    trackHeight: 4,
                                    thumbShape:
                                        const RoundSliderThumbShape(
                                      enabledThumbRadius: 7,
                                    ),
                                    activeTrackColor: Colors.white,
                                    inactiveTrackColor: Colors.white24,
                                    thumbColor: Colors.white,
                                    overlayColor: Colors.white24,
                                  ),
                                  child: Slider(
                                    min: 0,
                                    max: maxMs,
                                    value: sliderValue,
                                    onChangeStart: (v) {
                                      setState(() {
                                        _isDragging = true;
                                        _dragValue = v;
                                      });
                                    },
                                    onChanged: (v) {
                                      setState(() => _dragValue = v);
                                    },
                                    onChangeEnd: (v) {
                                      setState(() => _isDragging = false);
                                      unawaited(
                                        audioHandler.seek(
                                          Duration(milliseconds: v.round()),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        formatDuration(
                                          _isDragging
                                              ? _dragValue.round() ~/ 1000
                                              : position.inSeconds,
                                        ),
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        formatDuration(duration.inSeconds),
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                const _ShuffleButton(size: 24),
                                IconButton(
                                  icon: const Icon(
                                    FluentIcons.previous_24_filled,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                  onPressed: () => unawaited(
                                    audioHandler.skipToPrevious(
                                      playWhenReady:
                                          audioHandler.shouldContinuePlayback,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    if (playing) {
                                      unawaited(audioHandler.pause());
                                    } else {
                                      unawaited(audioHandler.play());
                                    }
                                  },
                                  child: Container(
                                    width: 66,
                                    height: 66,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      playing
                                          ? FluentIcons.pause_24_filled
                                          : FluentIcons.play_24_filled,
                                      color: Colors.black,
                                      size: 34,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    FluentIcons.next_24_filled,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                  onPressed: () => unawaited(
                                    audioHandler.skipToNext(
                                      playWhenReady:
                                          audioHandler.shouldContinuePlayback,
                                    ),
                                  ),
                                ),
                                const _RepeatButton(size: 24),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        _buildBottomActions(context, item),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildLyricsMode(
    BuildContext context,
    MediaItem? item,
    String title,
    String artist,
    String? artwork,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: artwork != null
                      ? CachedNetworkImage(
                          imageUrl: artwork,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) =>
                              const NullArtworkWidget(iconSize: 20),
                        )
                      : const NullArtworkWidget(iconSize: 20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  FluentIcons.chevron_down_24_regular,
                  color: Colors.white70,
                ),
                onPressed: () => setState(() => _showLyrics = false),
              ),
            ],
          ),
        ),
        Expanded(
          child: _LyricsPanel(mediaItem: item),
        ),
        _buildBottomActions(context, item),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildBottomActions(BuildContext context, MediaItem? item) {
    final audioId = item?.extras?['ytid']?.toString();
    final isLocal = isLocalSongId(audioId);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(
              FluentIcons.timer_24_regular,
              color: Colors.white70,
            ),
            onPressed: () => _showSleepTimerDialog(context),
          ),
          if (!offlineMode.value && !isLocal)
            IconButton(
              icon: const Icon(
                FluentIcons.album_add_24_regular,
                color: Colors.white70,
              ),
              onPressed: () {
                if (item != null) {
                  showAddToPlaylistDialog(
                    context,
                    song: mediaItemToMap(item),
                  );
                }
              },
            )
          else
            const SizedBox(width: 48),
          IconButton(
            icon: const Icon(
              FluentIcons.text_bullet_list_ltr_24_regular,
              color: Colors.white70,
            ),
            onPressed: () => _showQueueSheet(context),
          ),
          IconButton(
            icon: Icon(
              _showLyrics
                  ? FluentIcons.text_quote_24_filled
                  : FluentIcons.text_quote_24_regular,
              color: Colors.white,
            ),
            onPressed: () => setState(() => _showLyrics = !_showLyrics),
          ),
        ],
      ),
    );
  }

  void _showSongMenu(BuildContext context, MediaItem? item) {
    if (item == null) return;
    final artist = item.artist?.trim() ?? '';

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1A1A22),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                FluentIcons.receipt_play_24_regular,
                color: Colors.white,
              ),
              title: const Text(
                'Play next',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                await audioHandler.playNext(mediaItemToMap(item));
                if (context.mounted) {
                  showToast(context, context.l10n!.songAdded);
                }
              },
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _offlineNotifier,
              builder: (_, isOffline, __) => ListTile(
                leading: Icon(
                  isOffline
                      ? FluentIcons.cloud_dismiss_24_regular
                      : FluentIcons.cloud_arrow_down_24_regular,
                  color: Colors.white,
                ),
                title: Text(
                  isOffline ? 'Remove offline' : 'Add to offline song',
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _toggleOffline(item);
                },
              ),
            ),
            if (artist.isNotEmpty)
              ListTile(
                leading: const Icon(
                  FluentIcons.person_24_regular,
                  color: Colors.white,
                ),
                title: const Text(
                  'Go to artist',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  final path =
                      NavigationManager.artistPath(context, artist);
                  unawaited(
                    context.push(
                      path,
                      extra: {
                        'ytid': item.extras?['artistId'] ?? artist,
                        'title': artist,
                        'isArtist': true,
                        'list': [],
                      },
                    ),
                  );
                },
              ),
            ValueListenableBuilder<bool>(
              valueListenable: _likeNotifier,
              builder: (_, isLiked, __) => ListTile(
                leading: const Icon(
                  FluentIcons.heart_24_regular,
                  color: Colors.white,
                ),
                title: Text(
                  isLiked
                      ? 'Remove from liked songs'
                      : 'Add to liked song',
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _toggleLike(item);
                },
              ),
            ),
            ListTile(
              leading: const Icon(
                FluentIcons.album_add_24_regular,
                color: Colors.white,
              ),
              title: const Text(
                'Add to playlist',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(ctx);
                showAddToPlaylistDialog(
                  context,
                  song: mediaItemToMap(item),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleLike(MediaItem? item) async {
    final id = item?.extras?['ytid']?.toString();
    if (id == null) return;
    final original = _likeNotifier.value;
    _likeNotifier.value = !original;
    try {
      await updateSongLikeStatus(
        id,
        !original,
        songData: mediaItemToMap(item!),
      );
      if (mounted) {
        showToast(
          context,
          !original ? 'Added to liked songs' : 'Removed from liked songs',
          duration: const Duration(seconds: 1),
        );
      }
    } catch (_) {
      _likeNotifier.value = original;
    }
  }

  Future<void> _toggleOffline(MediaItem item) async {
    final id = item.extras?['ytid']?.toString();
    final original = _offlineNotifier.value;
    _offlineNotifier.value = !original;
    try {
      final bool success;
      if (original) {
        success = id != null &&
            await OfflinePlaylistService()
                .removeSongFromOfflineAndResync(id);
      } else {
        success = await makeSongOffline(mediaItemToMap(item));
      }
      if (!success) _offlineNotifier.value = original;
    } catch (_) {
      _offlineNotifier.value = original;
    }
  }

  void _showSleepTimerDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        var hours = 0;
        var minutes = 0;
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF16161E),
              title: Text(
                ctx.l10n!.sleepTimer,
                style: const TextStyle(color: Colors.white),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      ...[15, 30, 45, 60].map(
                        (mins) => ActionChip(
                          label: Text(
                            '$mins min',
                            style: const TextStyle(color: Colors.white),
                          ),
                          backgroundColor: Colors.white12,
                          onPressed: () {
                            setDialogState(() {
                              hours = mins ~/ 60;
                              minutes = mins % 60;
                            });
                          },
                        ),
                      ),
                      ActionChip(
                        label: Text(
                          ctx.l10n!.endOfSong,
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.white12,
                        onPressed: () {
                          audioHandler.setSleepTimerEndOfSong();
                          Navigator.pop(ctx);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${hours.toString().padLeft(2, '0')} : '
                    '${minutes.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    ctx.l10n!.cancel,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                FilledButton(
                  onPressed: () {
                    final d = Duration(hours: hours, minutes: minutes);
                    if (d.inSeconds > 0) {
                      audioHandler.setSleepTimer(d);
                    }
                    Navigator.pop(ctx);
                  },
                  child: Text(ctx.l10n!.setTimer),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ================= CUSTOM QUEUE SHEET =================
class _CustomQueueSheet extends StatelessWidget {
  const _CustomQueueSheet();

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.68;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: Container(
          height: maxHeight,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.86),
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white30,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 10),
                StreamBuilder<List<Map>>(
                  stream: audioHandler.queueAsMapStream,
                  builder: (context, snap) {
                    final queue = snap.data ?? const <Map>[];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          const Icon(
                            FluentIcons.text_bullet_list_ltr_24_filled,
                            color: Colors.white,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Queue',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${queue.length} songs',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ValueListenableBuilder<bool>(
                            valueListenable: shuffleNotifier,
                            builder: (_, value, __) => IconButton(
                              icon: Icon(
                                value
                                    ? FluentIcons.arrow_shuffle_24_filled
                                    : FluentIcons.arrow_shuffle_24_regular,
                                color: value
                                    ? const Color(0xFFFFD600)
                                    : Colors.white70,
                              ),
                              onPressed: () {
                                final next = !value;
                                shuffleNotifier.value = next;
                                unawaited(
                                  audioHandler.setShuffleMode(
                                    next
                                        ? AudioServiceShuffleMode.all
                                        : AudioServiceShuffleMode.none,
                                  ),
                                );
                              },
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              await audioHandler.stop();
                              audioHandler.updateQueue(const <MediaItem>[]);
                            },
                            icon: const Icon(
                              FluentIcons.dismiss_24_regular,
                              color: Colors.white,
                              size: 18,
                            ),
                            label: const Text(
                              'Clear',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 6),
                Divider(
                  color: Colors.white.withValues(alpha: 0.12),
                  height: 1,
                ),
                Expanded(
                  child: StreamBuilder<List<Map>>(
                    stream: audioHandler.queueAsMapStream,
                    builder: (context, queueSnap) {
                      final queue = queueSnap.data ?? const <Map>[];
                      if (queue.isEmpty) {
                        return const Center(
                          child: Text(
                            'Queue is empty',
                            style: TextStyle(color: Colors.white70),
                          ),
                        );
                      }

                      return StreamBuilder<MediaItem?>(
                        stream: audioHandler.mediaItem,
                        builder: (context, currentSnap) {
                          final currentId =
                              currentSnap.data?.extras?['ytid']?.toString();

                          return ListView.builder(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                            itemCount: queue.length,
                            itemBuilder: (context, index) {
                              final song = queue[index];
                              final ytid = song['ytid']?.toString();
                              final isCurrent =
                                  ytid != null && ytid == currentId;
                              final title = song['title']?.toString() ?? '';
                              final artist = song['artist']?.toString() ?? '';
                              final image = (song['lowResImage'] ??
                                      song['image'] ??
                                      song['highResImage'])
                                  ?.toString();

                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Material(
                                  color: isCurrent
                                      ? const Color(0xFF00C896)
                                          .withValues(alpha: 0.28)
                                      : Colors.white.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(12),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () {
                                      unawaited(
                                        audioHandler.skipToQueueItem(index),
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      child: Row(
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: SizedBox(
                                              width: 46,
                                              height: 46,
                                              child: image != null &&
                                                      image.isNotEmpty
                                                  ? CachedNetworkImage(
                                                      imageUrl: image,
                                                      fit: BoxFit.cover,
                                                      errorWidget:
                                                          (_, __, ___) =>
                                                              const NullArtworkWidget(
                                                        iconSize: 20,
                                                        size: 46,
                                                      ),
                                                    )
                                                  : const NullArtworkWidget(
                                                      iconSize: 20,
                                                      size: 46,
                                                    ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  artist,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            icon: Icon(
                                              isCurrent
                                                  ? FluentIcons.music_note_2_24_filled
                                                  : FluentIcons.apps_list_24_filled,
                                              color: isCurrent
                                                  ? Colors.white
                                                  : Colors.white54,
                                              size: 20,
                                            ),
                                            onPressed: () {
                                              unawaited(
                                                audioHandler
                                                    .skipToQueueItem(index),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShuffleButton extends StatelessWidget {
  const _ShuffleButton({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: shuffleNotifier,
      builder: (_, value, __) {
        return IconButton(
          icon: Icon(
            value
                ? FluentIcons.arrow_shuffle_24_filled
                : FluentIcons.arrow_shuffle_24_regular,
            color: value ? Colors.white : Colors.white70,
          ),
          iconSize: size,
          onPressed: () {
            final next = !value;
            shuffleNotifier.value = next;
            unawaited(
              audioHandler.setShuffleMode(
                next
                    ? AudioServiceShuffleMode.all
                    : AudioServiceShuffleMode.none,
              ),
            );
          },
        );
      },
    );
  }
}

class _RepeatButton extends StatelessWidget {
  const _RepeatButton({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AudioServiceRepeatMode>(
      valueListenable: repeatNotifier,
      builder: (_, repeatMode, __) {
        return IconButton(
          icon: Icon(
            repeatMode == AudioServiceRepeatMode.one
                ? FluentIcons.arrow_repeat_1_24_filled
                : repeatMode == AudioServiceRepeatMode.all
                    ? FluentIcons.arrow_repeat_all_24_filled
                    : FluentIcons.arrow_repeat_all_24_regular,
            color: repeatMode == AudioServiceRepeatMode.none
                ? Colors.white70
                : Colors.white,
          ),
          iconSize: size,
          onPressed: () {
            final next = switch (repeatMode) {
              AudioServiceRepeatMode.none => AudioServiceRepeatMode.all,
              AudioServiceRepeatMode.all => AudioServiceRepeatMode.one,
              _ => AudioServiceRepeatMode.none,
            };
            repeatNotifier.value = next;
            unawaited(audioHandler.setRepeatMode(next));
          },
        );
      },
    );
  }
}

class _LyricPreview extends StatefulWidget {
  const _LyricPreview({required this.item});

  final MediaItem? item;

  @override
  State<_LyricPreview> createState() => _LyricPreviewState();
}

class _LyricPreviewState extends State<_LyricPreview> {
  String? _key;
  Future<dynamic>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _LyricPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    _load();
  }

  void _load() {
    final title = widget.item?.title ?? '';
    final artist = widget.item?.artist ?? '';
    final key = '$artist-$title';
    if (key == _key) return;
    _key = key;
    _future = getSongLyricsResult(
      artist,
      title,
      duration: widget.item?.duration,
      album: widget.item?.album,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<dynamic>(
      future: _future,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const SizedBox(height: 40);
        }
        final lyrics = snap.data;
        if (lyrics == null || lyrics.isEmpty == true) {
          return const SizedBox(height: 40);
        }

        return StreamBuilder<PositionData>(
          stream: audioHandler.positionDataStream,
          builder: (context, posSnap) {
            final pos = posSnap.data?.position ?? Duration.zero;
            final idx = lyrics.lineIndexAt(pos);
            final lines = lyrics.synced as List<dynamic>? ?? const [];
            if (lines.isEmpty) return const SizedBox(height: 40);

            final safeIdx = idx.clamp(0, lines.length - 1);
            final current = lines[safeIdx].text as String? ?? '';
            final next = safeIdx + 1 < lines.length
                ? lines[safeIdx + 1].text as String? ?? ''
                : '';

            return ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    current,
                    softWrap: true,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (next.isNotEmpty)
                    Text(
                      next,
                      softWrap: true,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 14,
                        height: 1.3,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _LyricsPanel extends StatefulWidget {
  const _LyricsPanel({required this.mediaItem});

  final MediaItem? mediaItem;

  @override
  State<_LyricsPanel> createState() => _LyricsPanelState();
}

class _LyricsPanelState extends State<_LyricsPanel> {
  String? _key;
  Future<dynamic>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _LyricsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _load();
  }

  void _load() {
    final title = widget.mediaItem?.title ?? '';
    final artist = widget.mediaItem?.artist ?? '';
    final key = '$artist-$title';
    if (key == _key) return;
    _key = key;
    _future = getSongLyricsResult(
      artist,
      title,
      duration: widget.mediaItem?.duration,
      album: widget.mediaItem?.album,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<dynamic>(
      future: _future,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white70),
          );
        }
        final lyrics = snap.data;
        if (lyrics == null || lyrics.isEmpty == true) {
          return const Center(
            child: Text(
              'Lyrics not available',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          );
        }
        return SyncedLyricsView(lyrics: lyrics);
      },
    );
  }
}