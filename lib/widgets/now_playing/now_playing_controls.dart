import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/extensions/l10n.dart';
import 'package:musify/main.dart';
import 'package:musify/services/common_services.dart';
import 'package:musify/services/local_files_service.dart';
import 'package:musify/services/router_service.dart';
import 'package:musify/services/settings_manager.dart';
import 'package:musify/utilities/app_utils.dart';
import 'package:musify/utilities/flutter_toast.dart';
import 'package:musify/widgets/now_playing/marquee_text_widget.dart';
import 'package:musify/widgets/playback_icon_button.dart';
import 'package:musify/widgets/position_slider.dart';

class NowPlayingControls extends StatelessWidget {
  const NowPlayingControls({
    super.key,
    required this.size,
    required this.audioId,
    required this.adjustedIconSize,
    required this.adjustedMiniIconSize,
    required this.metadata,
  });

  final Size size;
  final dynamic audioId;
  final double adjustedIconSize;
  final double adjustedMiniIconSize;
  final MediaItem metadata;

  @override
  Widget build(BuildContext context) {
    final isDesktop = size.width > 800;

    final titleFontSize = getResponsiveTitleFontSize(size);
    final artistFontSize = getResponsiveArtistFontSize(size);
    final canOpenArtist = _canOpenArtist(metadata);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = constraints.maxHeight;
        final isCompact = availableHeight < 280;
        final isVeryCompact = availableHeight < 200;

        final spacing = isVeryCompact
            ? 2.0
            : isCompact
                ? 4.0
                : 8.0;
        final iconScale = isVeryCompact
            ? 0.65
            : isCompact
                ? 0.75
                : 1.0;
        final fontScale = isCompact ? 0.9 : 1.0;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isCompact) const Spacer(),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 16 : 24,
                vertical: spacing,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onLongPress: () =>
                              _copyNowPlayingSong(context, metadata),
                          child: MarqueeTextWidget(
                            text: metadata.title,
                            fontColor: Colors.white,
                            fontSize: titleFontSize * fontScale,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: spacing),
                        if (metadata.artist != null)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: canOpenArtist
                                ? () => _openArtistPage(context, metadata)
                                : null,
                            onLongPress: () =>
                                _copyNowPlayingSong(context, metadata),
                            child: MarqueeTextWidget(
                              text: metadata.artist!,
                              fontColor: Colors.white70,
                              fontSize: artistFontSize * fontScale,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  ),
                  _HeaderLikeButton(metadata: metadata),
                ],
              ),
            ),
            if (!isCompact) const Spacer(),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 400 : constraints.maxWidth,
              ),
              child: const PositionSlider(),
            ),
            SizedBox(height: spacing),
            PlayerControlButtons(
              metadata: metadata,
              iconSize: adjustedIconSize * iconScale,
              miniIconSize: adjustedMiniIconSize * iconScale,
            ),
            if (!isCompact) const Spacer(),
          ],
        );
      },
    );
  }

  bool _canOpenArtist(MediaItem metadata) {
    final info = _extractArtistInfo(metadata);
    if (isLocalSongId(info.sourceSongId)) return false;
    return !offlineMode.value &&
        (info.artist.isNotEmpty ||
            info.artistId.isNotEmpty ||
            info.sourceSongId.isNotEmpty);
  }

  void _openArtistPage(BuildContext context, MediaItem metadata) {
    final info = _extractArtistInfo(metadata);
    final lookup = info.artistId.isNotEmpty
        ? info.artistId
        : info.artist.isNotEmpty
            ? info.artist
            : info.sourceSongId;

    if (lookup.isEmpty) return;

    final router = GoRouter.of(context);
    final artistPath = NavigationManager.artistPath(context, lookup);
    final artistData = {
      'ytid': info.artistId.isNotEmpty ? info.artistId : lookup,
      if (info.artist.isNotEmpty) 'title': info.artist,
      if (info.sourceSongId.isNotEmpty) 'sourceSongId': info.sourceSongId,
      if (info.videoAuthor.isNotEmpty) 'videoAuthor': info.videoAuthor,
      'source': 'youtube-artist',
      'isArtist': true,
      'list': [],
    };

    Navigator.of(context).pop();
    unawaited(router.push(artistPath, extra: artistData));
  }

  ({String artist, String artistId, String sourceSongId, String videoAuthor})
      _extractArtistInfo(MediaItem metadata) {
    return (
      artist: metadata.artist?.trim() ?? '',
      artistId: metadata.extras?['artistId']?.toString().trim() ?? '',
      sourceSongId: metadata.extras?['ytid']?.toString().trim() ?? '',
      videoAuthor: metadata.extras?['videoAuthor']?.toString().trim() ?? '',
    );
  }
}

class _HeaderLikeButton extends StatefulWidget {
  const _HeaderLikeButton({required this.metadata});
  final MediaItem metadata;

  @override
  State<_HeaderLikeButton> createState() => _HeaderLikeButtonState();
}

class _HeaderLikeButtonState extends State<_HeaderLikeButton> {
  late final ValueNotifier<bool> _songLikeStatus;
  String? get audioId => widget.metadata.extras?['ytid']?.toString();

  @override
  void initState() {
    super.initState();
    _songLikeStatus = ValueNotifier<bool>(isSongAlreadyLiked(audioId));
    userLikedSongsList.addListener(_syncLikeStatus);
  }

  void _syncLikeStatus() {
    final newStatus = isSongAlreadyLiked(audioId);
    if (_songLikeStatus.value != newStatus) {
      _songLikeStatus.value = newStatus;
    }
  }

  @override
  void dispose() {
    userLikedSongsList.removeListener(_syncLikeStatus);
    _songLikeStatus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _songLikeStatus,
      builder: (context, isLiked, _) {
        return IconButton(
          icon: Icon(
            isLiked
                ? FluentIcons.heart_24_filled
                : FluentIcons.heart_24_regular,
            color: Colors.white,
            size: 26,
          ),
          onPressed: () async {
            final id = audioId;
            if (id == null) return;
            final original = _songLikeStatus.value;
            _songLikeStatus.value = !original;
            try {
              await updateSongLikeStatus(
                id,
                !original,
                songData: {
                  'ytid': id,
                  'title': widget.metadata.title,
                  'artist': widget.metadata.artist ?? '',
                  'image': widget.metadata.artUri?.toString() ?? '',
                },
              );
            } catch (e) {
              _songLikeStatus.value = original;
              logger.log('Error toggling like status', error: e);
            }
          },
        );
      },
    );
  }
}

Future<void> _copyNowPlayingSong(
  BuildContext context,
  MediaItem metadata,
) async {
  final artist = metadata.artist?.trim();
  final title = metadata.title.trim();
  final text = artist == null || artist.isEmpty ? title : '$artist - $title';
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) showToast(context, context.l10n!.songInfoCopied);
}

class PlayerControlButtons extends StatelessWidget {
  const PlayerControlButtons({
    super.key,
    required this.metadata,
    required this.iconSize,
    required this.miniIconSize,
  });

  final MediaItem metadata;
  final double iconSize;
  final double miniIconSize;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final responsiveIconSize = screenWidth < 360 ? iconSize * 0.85 : iconSize;
    final responsiveMiniIconSize =
        screenWidth < 360 ? miniIconSize * 0.85 : miniIconSize;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: <Widget>[
          _buildShuffleButton(context, responsiveMiniIconSize),
          const SizedBox(width: 10),
          Expanded(
            child: Center(
              child: _PlaybackControlsRow(
                controlIconSize: responsiveIconSize,
                buttonSpacing: 14,
              ),
            ),
          ),
          const SizedBox(width: 10),
          _buildRepeatButton(context, responsiveMiniIconSize),
        ],
      ),
    );
  }

  Widget _buildShuffleButton(BuildContext context, double size) {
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
          tooltip: context.l10n!.shuffle,
          iconSize: size,
          onPressed: () {
            audioHandler.setShuffleMode(
              value
                  ? AudioServiceShuffleMode.none
                  : AudioServiceShuffleMode.all,
            );
          },
        );
      },
    );
  }

  Widget _buildRepeatButton(BuildContext context, double size) {
    return StreamBuilder<List<MediaItem>>(
      stream: audioHandler.queue,
      builder: (context, snapshot) {
        final queue = snapshot.data ?? [];
        return ValueListenableBuilder<AudioServiceRepeatMode>(
          valueListenable: repeatNotifier,
          builder: (_, repeatMode, __) {
            final isActive = repeatMode != AudioServiceRepeatMode.none;

            return IconButton(
              icon: Icon(
                repeatMode == AudioServiceRepeatMode.one
                    ? FluentIcons.arrow_repeat_1_24_filled
                    : isActive
                        ? FluentIcons.arrow_repeat_all_24_filled
                        : FluentIcons.arrow_repeat_all_24_regular,
                color: isActive ? Colors.white : Colors.white70,
              ),
              tooltip: context.l10n!.repeat,
              iconSize: size,
              onPressed: () {
                final AudioServiceRepeatMode newMode;
                if (repeatMode == AudioServiceRepeatMode.none) {
                  newMode = queue.length <= 1
                      ? AudioServiceRepeatMode.one
                      : AudioServiceRepeatMode.all;
                } else if (repeatMode == AudioServiceRepeatMode.all) {
                  newMode = AudioServiceRepeatMode.one;
                } else {
                  newMode = AudioServiceRepeatMode.none;
                }
                repeatNotifier.value = newMode;
                audioHandler.setRepeatMode(newMode);
              },
            );
          },
        );
      },
    );
  }
}

class _PlaybackControlsRow extends StatelessWidget {
  const _PlaybackControlsRow({
    required this.controlIconSize,
    required this.buttonSpacing,
  });

  final double controlIconSize;
  final double buttonSpacing;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<MediaItem>>(
      stream: audioHandler.queue,
      builder: (context, snapshot) {
        return ValueListenableBuilder<AudioServiceRepeatMode>(
          valueListenable: repeatNotifier,
          builder: (_, repeatMode, __) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(
                    FluentIcons.previous_24_filled,
                    color: Colors.white,
                  ),
                  iconSize: controlIconSize,
                  onPressed: () => audioHandler.skipToPrevious(),
                ),
                SizedBox(width: buttonSpacing),
                PlaybackIconButton(
                  iconColor: Colors.black,
                  backgroundColor: Colors.white,
                  iconSize: controlIconSize * 1.1,
                  padding: const EdgeInsets.all(16),
                  shape: const CircleBorder(),
                ),
                SizedBox(width: buttonSpacing),
                IconButton(
                  icon: const Icon(
                    FluentIcons.next_24_filled,
                    color: Colors.white,
                  ),
                  iconSize: controlIconSize,
                  onPressed: () => repeatMode == AudioServiceRepeatMode.one
                      ? audioHandler.playAgain()
                      : audioHandler.skipToNext(),
                ),
              ],
            );
          },
        );
      },
    );
  }
}