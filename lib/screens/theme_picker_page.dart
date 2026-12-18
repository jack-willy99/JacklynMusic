import 'package:material_ui/material_ui.dart';
import 'package:musify/main.dart' show Musify;
import 'package:musify/services/data_manager.dart';
import 'package:musify/services/settings_manager.dart';
import 'package:musify/theme/app_themes.dart';
import 'package:musify/widgets/themed_card.dart';

class ThemePickerPage extends StatelessWidget {
  const ThemePickerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final current = getThemeStyleFromColor(primaryColorSetting);

    final entries = <(AppThemeStyle, String, int)>[
      (AppThemeStyle.neoBrutalism, 'Neo-Brutalism', AppThemeKeys.neoBrutalism),
      (
        AppThemeStyle.glassmorphism,
        'Glassmorphism',
        AppThemeKeys.glassmorphism,
      ),
      (AppThemeStyle.bentoGrid, 'Bento Grid', AppThemeKeys.bentoGrid),
      (AppThemeStyle.neumorphism, 'Neumorphism', AppThemeKeys.neumorphism),
      (AppThemeStyle.neonDark, 'Dark Neon', AppThemeKeys.neonDark),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Tema')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ThemedCard(
                onTap: () {
                  addOrUpdateData<int>('settings', 'accentColor', e.$3);
                  primaryColorSetting = Color(e.$3);
                  Musify.updateAppState(
                    context,
                    newAccentColor: Color(e.$3),
                    useSystemColor: false,
                  );
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        e.$2,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (current == e.$1)
                      Icon(Icons.check, color: Theme.of(context).colorScheme.primary),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}