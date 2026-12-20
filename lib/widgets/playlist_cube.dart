import 'dart:ui';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/extensions/l10n.dart';
import 'package:musify/theme/app_theme_extensions.dart';
import 'package:musify/theme/app_themes.dart';
import 'package:musify/widgets/playlist_artwork.dart';

class PlaylistCube extends StatelessWidget {
  const PlaylistCube(
    this.playlist, {
    super.key,
    this.playlistData,
    this.cubeIcon = FluentIcons.text_bullet_list_24_filled,
    this.size = 220,
    this.borderRadius = 16,
    this.showTypeLabel = true,
  });

  final Map? playlistData;
  final Map playlist;
  final IconData cubeIcon;
  final double size;
  final double borderRadius;
  final bool showTypeLabel;

  static const double typeLabelOffset = 10;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = getStyleFromTheme(theme);
    final effects = switch (style) {
      AppThemeStyle.neumorphism => AppThemeEffects.neu,
      AppThemeStyle.neoBrutalism => AppThemeEffects.brutal,
      AppThemeStyle.neonDark => AppThemeEffects.neon,
      AppThemeStyle.bentoGrid => AppThemeEffects.bento,
      AppThemeStyle.glassmorphism => AppThemeEffects.glass,
    };

    final radius = style == AppThemeStyle.neoBrutalism
        ? BorderRadius.zero
        : BorderRadius.circular(style == AppThemeStyle.glassmorphism ? 22 : borderRadius);
    final borderColor = style == AppThemeStyle.neoBrutalism
        ? const Color(0xFF111111)
        : theme.colorScheme.outline;

    final stack = Stack(
      children: [
        PlaylistArtwork(
          playlistArtwork: playlist['image'],
          size: size,
          cubeIcon: cubeIcon,
        ),
        if (showTypeLabel && playlist['image'] != null)
          Positioned(
            top: typeLabelOffset,
            right: typeLabelOffset,
            child: _buildLabel(context),
          ),
      ],
    );

    if (effects.useGlassBackdrop) {
      return ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: effects.glassBlurSigma,
            sigmaY: effects.glassBlurSigma,
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: Colors.white.withValues(alpha: effects.glassBorderOpacity),
                width: 1.5,
              ),
            ),
            child: stack,
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: borderColor,
          width: style == AppThemeStyle.neoBrutalism ? 2.5 : 1.5,
        ),
        boxShadow: effects.cardShadows(pressed: false),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: stack,
      ),
    );
  }

  Widget _buildLabel(BuildContext context) {
    final theme = Theme.of(context);
    final style = getStyleFromTheme(theme);
    final colorScheme = theme.colorScheme;
    final isAlbum = playlist['isAlbum'] == true;

    final labelColor = switch (style) {
      AppThemeStyle.neoBrutalism => const Color(0xFF00C896),
      AppThemeStyle.bentoGrid => const Color(0xFF34D399),
      AppThemeStyle.neonDark => const Color(0xFFE040FB),
      _ => colorScheme.primaryContainer,
    };

    return Container(
      decoration: BoxDecoration(
        color: labelColor,
        borderRadius: style == AppThemeStyle.neoBrutalism
            ? BorderRadius.zero
            : BorderRadius.circular(8),
        border: style == AppThemeStyle.neoBrutalism
            ? Border.all(color: const Color(0xFF111111), width: 2)
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(
        isAlbum ? context.l10n!.album : context.l10n!.playlist,
        style: TextStyle(
          color: style == AppThemeStyle.neoBrutalism || style == AppThemeStyle.bentoGrid
              ? const Color(0xFF111111)
              : colorScheme.onPrimaryContainer,
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}