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
    final radius = style == AppThemeStyle.neoBrutalism
        ? BorderRadius.zero
        : BorderRadius.circular(
            style == AppThemeStyle.glassmorphism ? 22 : borderRadius,
          );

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

    if (style == AppThemeStyle.neoBrutalism) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: radius,
          border: Border.all(color: const Color(0xFF111111), width: 2.0),
          boxShadow: const [
            BoxShadow(
              color: Color(0xFF111111),
              offset: Offset(4, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: stack,
        ),
      );
    }

    if (style == AppThemeStyle.neonDark) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: theme.colorScheme.outline,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withValues(alpha: 0.45),
              offset: Offset.zero,
              blurRadius: 14,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: stack,
        ),
      );
    }

    return ClipRRect(
      borderRadius: radius,
      child: stack,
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
          color: style == AppThemeStyle.neoBrutalism ||
                  style == AppThemeStyle.bentoGrid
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