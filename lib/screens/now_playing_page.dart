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
import 'package:musify/main.dart';
import 'package:musify/services/playlists_manager.dart';
import 'package:musify/services/settings_manager.dart';
import 'package:musify/utilities/formatter.dart';
import 'package:musify/widgets/no_artwork_cube.dart';

class NowPlayingPage extends StatefulWidget {
  const NowPlayingPage({super.key});

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage> {
  bool _showLyrics = false;
  bool _isLiked = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<MediaItem?>(
      stream: audioHandler.mediaItem,
      builder: (context, mediaSnapshot) {
        final mediaItem = mediaSnapshot.data;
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
            final repeatMode = state?.repeatMode ?? AudioServiceRepeatMode.none;
            final shuffleMode = state?.shuffleMode ?? AudioServiceShuffleMode.none;

            return Scaffold(
              backgroundColor: const Color(0xFF0A0A0F),
              body: Stack(
                fit: StackFit.expand,
                children: [
                  // Background blur album art (mode biasa)
                  if (artwork != null && !_showLyrics)
                    Positioned.fill(
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
                        child: CachedNetworkImage(
                          imageUrl: artwork,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  // Lapisan gelap biar teks terbaca
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: _showLyrics
                              ? [
                                  const Color(0xFF0A0A0F),
                                  const Color(0xFF0A0A0F),
                                ]
                              : [
                                  Colors.black.withValues(alpha: 0.15),
                                  Colors.black.withValues(alpha: 0.85),
                                  const Color(0xFF0A0A0F),
                                ],
                          stops: _showLyrics
                              ? null
                              : const [0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: _showLyrics
                        ? _buildLyricsMode(
                            context,
                            title,
                            artist,
                            artwork,
                            position,
                            playing,
                            repeatMode,
                            shuffleMode,
                          )
                        : _buildNormalMode(
                            context,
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
    String title,
    String artist,
    String? artwork,
    Duration position,
    Duration duration,
    bool playing,
    AudioServiceRepeatMode repeatMode,
    AudioServiceShuffleMode shuffleMode,
  ) {
    return Column(
      children: [
        // Top bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(
                  FluentIcons.chevron_down_24_regular,
                  color: Colors.white,
                ),
                onPressed: () => context.pop(),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(
                  FluentIcons.more_vertical_24_regular,
                  color: Colors.white,
                ),
                onPressed: () {},
              ),
            ],
          ),
        ),
        const Spacer(),

        // Album art besar rounded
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
        const SizedBox(height: 28),

        // Judul + artis + tombol love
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
              IconButton(
                icon: Icon(
                  _isLiked
                      ? FluentIcons.heart_24_filled
                      : FluentIcons.heart_24_regular,
                  color: Colors.white,
                  size: 26,
                ),
                onPressed: () {
                  setState(() => _isLiked = !_isLiked);
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Progress bar + waktu
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sedang diputar',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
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
                  max: duration.inMilliseconds > 0
                      ? duration.inMilliseconds.toDouble()
                      : 1,
                  value: position.inMilliseconds
                      .clamp(0, duration.inMilliseconds)
                      .toDouble(),
                  onChanged: (v) {
                    audioHandler.seek(Duration(milliseconds: v.round()));
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatDuration(position.inSeconds),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    formatDuration(position.inSeconds),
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

        const SizedBox(height: 12),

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
              // Tombol play/pause bulat putih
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

        const SizedBox(height: 16),

        // Bottom icons
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 42),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(
                  FluentIcons.timer_24_regular,
                  color: Colors.white70,
                ),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(
                  FluentIcons.arrow_repeat_all_24_regular,
                  color: Colors.white70,
                ),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(
                  FluentIcons.text_bullet_list_ltr_24_regular,
                  color: Colors.white70,
                ),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(
                  FluentIcons.text_quote_24_regular,
                  color: Colors.white,
                ),
                onPressed: () => setState(() => _showLyrics = true),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  // ================= MODE LIRIK =================
  Widget _buildLyricsMode(
    BuildContext context,
    String title,
    String artist,
    String? artwork,
    Duration position,
    bool playing,
    AudioServiceRepeatMode repeatMode,
    AudioServiceShuffleMode shuffleMode,
  ) {
    // Contoh lirik statis — nanti tinggal sambungkan ke synced lyrics kamu
    final lines = [
      'Menembus sekat memaksa tadir',
      'Terus berlari tak mempelajari',
      'Salah sesal di dalam diri',
      'Angannya',
      'Terus berlari tak mempelajari',
    ];

    return Column(
      children: [
        // Header kecil: album kecil + judul + artis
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
            ],
          ),
        ),

        // Daftar lirik
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            itemCount: lines.length,
            itemBuilder: (context, index) {
              final isActive = index == 1; // contoh baris aktif
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  lines[index],
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.white38,
                    fontSize: isActive ? 22 : 18,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    height: 1.35,
                  ),
                ),
              );
            },
          ),
        ),

        // Bottom icons sama seperti mode biasa
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 42),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(
                  FluentIcons.timer_24_regular,
                  color: Colors.white70,
                ),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(
                  FluentIcons.arrow_repeat_all_24_regular,
                  color: Colors.white70,
                ),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(
                  FluentIcons.text_bullet_list_ltr_24_regular,
                  color: Colors.white70,
                ),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(
                  FluentIcons.text_quote_24_filled,
                  color: Colors.white,
                ),
                onPressed: () => setState(() => _showLyrics = false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}