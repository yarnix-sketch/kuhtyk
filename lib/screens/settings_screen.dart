import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../data/drive_backup.dart';
import '../theme.dart';
import '../widgets/illustrations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  String _when(DateTime? t) {
    if (t == null) return 'ще не було';
    final now = DateTime.now();
    final hm = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    if (now.year == t.year && now.month == t.month && now.day == t.day) return 'сьогодні о $hm';
    return '${t.day.toString().padLeft(2, '0')}.${t.month.toString().padLeft(2, '0')}.${t.year} о $hm';
  }

  void _snack(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final backup = context.watch<DriveBackup>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Налаштування')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          KCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(backup.enabled ? Icons.cloud_done_rounded : Icons.cloud_outlined,
                        color: backup.enabled ? KColors.green : KColors.ink, size: 30),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Резервна копія на Google Диску', style: theme.textTheme.titleMedium)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Кожен рецепт зберігається звичайним документом у папці «Кухтик» на твоєму Диску. '
                  'Його можна відкрити й прочитати навіть без додатку. Кухтик бачить лише свої файли.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                if (!backup.supported)
                  Text('У веб-версії резервна копія недоступна, встанови додаток на телефон.',
                      style: theme.textTheme.bodySmall)
                else if (!backup.enabled)
                  KButton(
                    label: 'Увімкнути через Google',
                    icon: Icons.login_rounded,
                    expand: true,
                    onPressed: backup.busy
                        ? null
                        : () async {
                            final ok = await backup.connect();
                            if (context.mounted) {
                              _snack(context, ok ? 'Готово! Копію збережено на Диску' : (backup.lastError ?? 'Не вдалося'));
                            }
                          },
                  )
                else ...[
                  Text('Остання копія: ${_when(backup.lastBackup)}', style: theme.textTheme.bodySmall),
                  if (backup.lastError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(backup.lastError!,
                          style: const TextStyle(color: KColors.tomatoDeep, fontWeight: FontWeight.w700)),
                    ),
                  const SizedBox(height: 12),
                  KButton(
                    label: backup.busy ? 'Зберігаю…' : 'Зберегти зараз',
                    icon: Icons.backup_rounded,
                    expand: true,
                    onPressed: backup.busy ? null : () => backup.backupNow(),
                  ),
                  const SizedBox(height: 10),
                  if (backup.folderUrl != null)
                    KButton(
                      label: 'Відкрити папку на Диску',
                      icon: Icons.folder_open_rounded,
                      color: KColors.white,
                      foreground: KColors.ink,
                      expand: true,
                      onPressed: () => launchUrl(Uri.parse(backup.folderUrl!), mode: LaunchMode.externalApplication),
                    ),
                ],
                if (backup.supported) ...[
                  const SizedBox(height: 10),
                  KButton(
                    label: 'Відновити з Диску',
                    icon: Icons.restore_rounded,
                    color: KColors.white,
                    foreground: KColors.ink,
                    expand: true,
                    onPressed: backup.busy
                        ? null
                        : () async {
                            final n = await backup.restore();
                            if (!context.mounted) return;
                            _snack(
                              context,
                              n == null
                                  ? (backup.lastError ?? 'Не вдалося')
                                  : n == 0
                                      ? (backup.lastError ?? 'Усі рецепти вже на місці')
                                      : 'Відновлено рецептів: $n',
                            );
                          },
                  ),
                ],
                if (backup.enabled)
                  TextButton(
                    onPressed: () => backup.disconnect(),
                    child: const Text('Вимкнути резервну копію',
                        style: TextStyle(color: KColors.inkSoft, fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          KCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined, color: KColors.ink),
                  title: const Text('Політика конфіденційності', style: TextStyle(fontWeight: FontWeight.w700)),
                  onTap: () => launchUrl(Uri.parse(kPrivacyUrl), mode: LaunchMode.externalApplication),
                ),
                ListTile(
                  leading: const Icon(Icons.description_outlined, color: KColors.ink),
                  title: const Text('Ліцензії', style: TextStyle(fontWeight: FontWeight.w700)),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Кухтик',
                    applicationIcon: const Padding(padding: EdgeInsets.all(8), child: KLogo(size: 64)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Center(child: KLogo(size: 64)),
          const SizedBox(height: 6),
          Center(child: Text('Кухтик · сімейні рецепти', style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}
