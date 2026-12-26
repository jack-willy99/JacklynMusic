/*
 *     Copyright (C) 2026 Valeri Gokadze
 *
 *     Musify is free software: you can redistribute it and/or modify
 *     it under the terms of the GNU General Public License as published by
 *     the Free Software Foundation, either version 3 of the License, or
 *     (at your option) any later version.
 *
 *     Musify is distributed in the hope that it will be useful,
 *     but WITHOUT ANY WARRANTY; without even the implied warranty of
 *     MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *     GNU General Public License for more details.
 *
 *     You should have received a copy of the GNU General Public License
 *     along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'dart:async';
import 'dart:ui';

import 'package:audio_service/audio_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/extensions/l10n.dart';
import 'package:musify/main.dart';
import 'package:musify/services/common_services.dart';
import 'package:musify/services/local_files_service.dart';
import 'package:musify/services/playlist_download_service.dart';
import 'package:musify/services/router_service.dart';
import 'package:musify/services/settings_manager.dart';
import 'package:musify/theme/app_themes.dart';
import 'package:musify/utilities/flutter_bottom_sheet.dart';
import 'package:musify/utilities/flutter_toast.dart';
import 'package:musify/utilities/formatter.dart';
import 'package:musify/utilities/mediaitem.dart';
import 'package:musify/utilities/playlist_dialogs.dart';
import 'package:musify/widgets/no_artwork_cube.dart';
import 'package:musify/widgets/now_playing/synced_lyrics_view.dart';
import 'package:musify/widgets/queue_list_view.dart';

class NowPlayingPage extends StatefulWidget {
  const NowPlayingPage({super.key});

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage> {
  bool _showLyrics = false;
  final ValueNotifier<bool> _songLikeStatus = ValueNotifier(false);
  final ValueNotifier<bool> _songOfflineStatus = ValueNotifier(false);
  String? _lastAudioId;
  double _dragValue = 0;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    userLikedSongsList.addListener(_syncLikeStatus);
    userOfflineSongs.addListener(_syncOfflineStatus);
  }

  @override
  void dispose() {
    userLikedSongsList.removeListener(_syncLikeStatus);
    userOfflineSongs.removeListener(_syncOfflineStatus);
    _songLikeStatus.dispose();
    _songOfflineStatus.dispose();
    super.dispose();
  }

  void _syncLikeStatus() {
    _songLikeStatus.value = isSongAlreadyLiked(_lastAudioId);
  }

  void _syncOfflineStatus() {
    _songOfflineStatus.value = isSongAlreadyOffline(_lastAudioId);
  }

  void _syncStatusForSong(MediaItem? item) {
    final id = item?.extras?['ytid']?.toString();
    if (id == _lastAudioId) return;
    _lastAudioId = id;
    _songLikeStatus.value = isSongAlreadyLiked(id);
    _songOfflineStatus.value = isSongAlreadyOffline(id);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<MediaItem?>(
      stream: audioHandler.mediaItem,
      builder: (context, mediaSnapshot) {
        final mediaItem = mediaSnapshot.data;
        _syncStatusForSong(mediaItem);

        final title = mediaItem?.title ?? 'Unknown';
        final artist = mediaItem?.artist ?? '';
        final artwork = mediaItem?.artUri?.toString();

        return StreamBuilder<PlaybackState>(
          stream: audioHandler.playbackState,
          builder: (context, stateSnapshot) {
            final state = stateSnapshot.data;
            final playing = state?.playing ?? false;
            final position = state?.updatePosition ?? Duration.zero;
            final duration = mediaItem?.duration ?? Duration.zero;
            final repeatMode =
                state?.repeatMode ?? AudioServiceRepeatMode.none;
            final shuffleMode =
                state?.shuffleMode ?? AudioServiceShuffleMode.none;

            return Scaffold(
              backgroundColor: const Color(0xFF0A0A0F),
              body: Stack(
                fit: StackFit.expand,
                children: [
                  if (artwork != null && !_showLyrics)
                    Positioned.fill(
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
                        child: CachedNetworkImage(
                          imageUrl: artwork,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) =>
                              const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: _showLyrics
                              ? const [
                                  Color(0xFF0A0A0F),
                                  Color(0xFF0A0A0F),
                                ]
                              : [
                                  Colors.black.withValues(alpha: 0.15),
                                  Colors.black.withValues(alpha: 0.85),
                                  const Color(0xFF0A0A0F),
                                ],
                          stops:
                              _showLyrics ? null : const [0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: _showLyrics
                        ? _buildLyricsMode(
                            context,
                            mediaItem,
                            title,
                            artist,
                            artwork,
                            position,
                          )
                        : _buildNormalMode(
                            context,
                            mediaItem,
                            title,
                            artist,
                            artwork,
                            position,
                            duration,
                            playing,
                            repeatMode,
                            shuffleMode,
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

  // ================= MODE BIASA =================
  Widget _buildNormalMode(
    BuildContext context,
    MediaItem? mediaItem,
    String title,
    String artist,
    String? artwork,
    Duration position,
    Duration duration,
    bool playing,
    AudioServiceRepeatMode repeatMode,
    AudioServiceShuffleMode shuffleMode,
  ) {
    final maxMs = duration.inMilliseconds > 0
        ? duration.inMilliseconds.toDouble()
        : 1.0;
    final sliderValue = _isDragging
        ? _dragValue
        : position.inMilliseconds.clamp(0, maxMs.toInt()).toDouble();

    return Column(
      children: [
        // Top bar: back + menu 3 titik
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
                onPressed: () => _showSongMenu(context, mediaItem),
              ),
            ],
          ),
        ),
        const Spacer(),

        // Thumbnail pas di tengah
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: artwork != null
                  ? CachedNetworkImage(
                      imageUrl: artwork,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) =>
                          const NullArtworkWidget(iconSize: 60),
                    )
                  : const NullArtworkWidget(iconSize: 60),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Judul + artis + tombol love (fungsi liked song asli)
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
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: _songLikeStatus,
                builder: (_, isLiked, __) => IconButton(
                  icon: Icon(
                    isLiked
                        ? FluentIcons.heart_24_filled
                        : FluentIcons.heart_24_regular,
                    color: Colors.white,
                    size: 26,
                  ),
                  onPressed: () => _toggleLike(mediaItem),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Preview 2 baris lirik aktif + slider + waktu
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LyricPreview(
                title: title,
                artist: artist,
                mediaItem: mediaItem,
                position: position,
              ),
              const SizedBox(height: 6),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(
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
                    audioHandler.seek(Duration(milliseconds: v.round()));
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Tombol kontrol utama
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(
                  shuffleMode == AudioServiceShuffleMode.all
                      ? FluentIcons.arrow_shuffle_24_filled
                      : FluentIcons.arrow_shuffle_24_regular,
                  color: shuffleMode == AudioServiceShuffleMode.all
                      ? Colors.white
                      : Colors.white70,
                ),
                onPressed: () {
                  audioHandler.setShuffleMode(
                    shuffleMode == AudioServiceShuffleMode.all
                        ? AudioServiceShuffleMode.none
                        : AudioServiceShuffleMode.all,
                  );
                },
              ),
              IconButton(
                icon: const Icon(
                  FluentIcons.previous_24_filled,
                  color: Colors.white,
                  size: 32,
                ),
                onPressed: () => audioHandler.skipToPrevious(
                  playWhenReady: audioHandler.shouldContinuePlayback,
                ),
              ),
              GestureDetector(
                onTap: () =>
                    playing ? audioHandler.pause() : audioHandler.play(),
                child: Container(
                  width: 68,
                  height: 68,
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
                onPressed: () => audioHandler.skipToNext(
                  playWhenReady: audioHandler.shouldContinuePlayback,
                ),
              ),
              IconButton(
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
                onPressed: () {
                  final next = switch (repeatMode) {
                    AudioServiceRepeatMode.none => AudioServiceRepeatMode.all,
                    AudioServiceRepeatMode.all => AudioServiceRepeatMode.one,
                    _ => AudioServiceRepeatMode.none,
                  };
                  audioHandler.setRepeatMode(next);
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Bottom actions: timer, add playlist, queue, lyrics
        _buildBottomActions(context, mediaItem),
        const SizedBox(height: 10),
      ],
    );
  }

  // ================= MODE LIRIK =================
  Widget _buildLyricsMode(
    BuildContext context,
    MediaItem? mediaItem,
    String title,
    String artist,
    String? artwork,
    Duration position,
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
          child: _RealLyricsView(mediaItem: mediaItem),
        ),
        _buildBottomActions(context, mediaItem),
        const SizedBox(height: 10),
      ],
    );
  }

  // ================= BOTTOM ACTIONS =================
  Widget _buildBottomActions(BuildContext context, MediaItem? mediaItem) {
    final audioId = mediaItem?.extras?['ytid']?.toString();
    final isLocal = isLocalSongId(audioId);
    final isRadio = mediaItem?.extras?['isLive'] == true;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 1. Sleep timer
          IconButton(
            icon: const Icon(
              FluentIcons.timer_24_regular,
              color: Colors.white70,
            ),
            onPressed: () => _showSleepTimerDialog(context),
          ),
          // 2. Add to playlist
          if (!offlineMode.value && !isRadio && !isLocal)
            IconButton(
              icon: const Icon(
                FluentIcons.album_add_24_regular,
                color: Colors.white70,
              ),
              onPressed: () {
                if (mediaItem != null) {
                  showAddToPlaylistDialog(
                    context,
                    song: mediaItemToMap(mediaItem),
                  );
                }
              },
            )
          else
            const SizedBox(width: 48),
          // 3. Queue
          IconButton(
            icon: const Icon(
              FluentIcons.text_bullet_list_ltr_24_regular,
              color: Colors.white70,
            ),
            onPressed: () => showCustomBottomSheet(
              context,
              const QueueWidget(isBottomSheet: true),
            ),
          ),
          // 4. Lyrics toggle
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

  // ================= MENU 3 TITIK =================
  void _showSongMenu(BuildContext context, MediaItem? mediaItem) {
    if (mediaItem == null) return;
    final audioId = mediaItem.extras?['ytid']?.toString();
    final artist = mediaItem.artist?.trim() ?? '';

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
                await audioHandler.playNext(mediaItemToMap(mediaItem));
                if (context.mounted) {
                  showToast(context, context.l10n!.songAdded);
                }
              },
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _songOfflineStatus,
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
                  await _toggleOffline(mediaItem);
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
                        'ytid': mediaItem.extras?['artistId'] ?? artist,
                        'title': artist,
                        'isArtist': true,
                        'list': [],
                      },
                    ),
                  );
                },
              ),
            ValueListenableBuilder<bool>(
              valueListenable: _songLikeStatus,
              builder: (_, isLiked, __) => ListTile(
                leading: const Icon(
                  FluentIcons.heart_24_regular,
                  color: Colors.white,
                ),
                title: Text(
                  isLiked ? 'Remove from liked songs' : 'Add to liked song',
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _toggleLike(mediaItem);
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
                  song: mediaItemToMap(mediaItem),
                );
              },
            ),
            if (audioId != null)
              const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleLike(MediaItem? mediaItem) async {
    final id = mediaItem?.extras?['ytid']?.toString();
    if (id == null) return;
    final original = _songLikeStatus.value;
    _songLikeStatus.value = !original;
    try {
      await updateSongLikeStatus(
        id,
        !original,
        songData: mediaItemToMap(mediaItem!),
      );
      if (mounted) {
        showToast(
          context,
          !original ? 'Added to liked songs' : 'Removed from liked songs',
          duration: const Duration(seconds: 1),
        );
      }
    } catch (e) {
      _songLikeStatus.value = original;
    }
  }

  Future<void> _toggleOffline(MediaItem mediaItem) async {
    final id = mediaItem.extras?['ytid']?.toString();
    final original = _songOfflineStatus.value;
    _songOfflineStatus.value = !original;
    try {
      final bool success;
      if (original) {
        success = id != null &&
            await OfflinePlaylistService()
                .removeSongFromOfflineAndResync(id);
      } else {
        success = await makeSongOffline(mediaItemToMap(mediaItem));
      }
      if (!success) _songOfflineStatus.value = original;
    } catch (_) {
      _songOfflineStatus.value = original;
    }
  }

  // ================= SLEEP TIMER =================
  void _showSleepTimerDialog(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    showDialog<void>(
      context: context,
      builder: (context) {
        final duration = sleepTimerNotifier.value ?? Duration.zero;
        var hours = duration.inMinutes ~/ 60;
        var minutes = duration.inMinutes % 60;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    FluentIcons.timer_24_regular,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    context.l10n!.sleepTimer,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n!.selectDuration,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      ...[15, 30, 45, 60].map(
                        (mins) => ActionChip(
                          label: Text('$mins min'),
                          onPressed: () {
                            setState(() {
                              hours = mins ~/ 60;
                              minutes = mins % 60;
                            });
                          },
                        ),
                      ),
                      ActionChip(
                        label: Text(context.l10n!.endOfSong),
                        onPressed: () {
                          audioHandler.setSleepTimerEndOfSong();
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${hours.toString().padLeft(2, '0')} : '
                        '${minutes.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.l10n!.cancel),
                ),
                FilledButton(
                  onPressed: () {
                    final d = Duration(hours: hours, minutes: minutes);
                    if (d.inSeconds > 0) {
                      audioHandler.setSleepTimer(d);
                    }
                    Navigator.pop(context);
                  },
                  child: Text(context.l10n!.setTimer),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Preview 2 baris lirik aktif di mode biasa.
class _LyricPreview extends StatefulWidget {
  const _LyricPreview({
    required this.title,
    required this.artist,
    required this.mediaItem,
    required this.position,
  });

  final String title;
  final String artist;
  final MediaItem? mediaItem;
  final Duration position;

  @override
  State<_LyricPreview> createState() => _LyricPreviewState();
}

class _LyricPreviewState extends State<_LyricPreview> {
  String? _key;
  List<dynamic> _lines = const [];

  @override
  void didUpdateWidget(covariant _LyricPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newKey = '${widget.artist}-${widget.title}';
    if (newKey != _key) {
      _key = newKey;
      _load();
    }
  }

  Future<void> _load() async {
    final lyrics = await getSongLyricsResult(
      widget.artist,
      widget.title,
      duration: widget.mediaItem?.duration,
      album: widget.mediaItem?.album,
    );
    if (!mounted) return;
    setState(() {
      _lines = lyrics?.synced ?? const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_lines.isEmpty) {
      return const SizedBox(height: 34);
    }
    int active = 0;
    for (var i = 0; i < _lines.length; i++) {
      if (_lines[i].start <= widget.position) {
        active = i;
      } else {
        break;
      }
    }
    final current = _lines[active].text as String? ?? '';
    final next = active + 1 < _lines.length
        ? (_lines[active + 1].text as String? ?? '')
        : '';

    return SizedBox(
      height: 34,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            current,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (next.isNotEmpty)
            Text(
              next,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.45),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }
}

/// Menampilkan lirik asli lagu, dengan efek blur bertingkat.
class _RealLyricsView extends StatelessWidget {
  const _RealLyricsView({required this.mediaItem});

  final MediaItem? mediaItem;

  @override
  Widget build(BuildContext context) {
    return _LyricsLoader(mediaItem: mediaItem);
  }
}

class _LyricsLoader extends StatefulWidget {
  const _LyricsLoader({required this.mediaItem});

  final MediaItem? mediaItem;

  @override
  State<_LyricsLoader> createState() => _LyricsLoaderState();
}

class _LyricsLoaderState extends State<_LyricsLoader> {
  String? _key;
  Future<dynamic>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _LyricsLoader oldWidget) {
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
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white70),
          );
        }
        final lyrics = snapshot.data;
        if (lyrics == null || lyrics.isEmpty == true) {
          return const Center(
            child: Text(
              'Lyrics not available',
              style: TextStyle(color: Colors.white70),
            ),
          );
        }
        return SyncedLyricsView(lyrics: lyrics);
      },
    );
  }
}