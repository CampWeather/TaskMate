import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/notification_service.dart';
import '../models/task.dart';
import '../utils/app_info.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/theme_viewmodel.dart';
import '../widgets/confirm_dialog.dart';

/// Halaman 6 — Pengaturan (Dark Mode, kelola data, tentang aplikasi).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  bool _isDark(BuildContext context, ThemeMode mode) {
    if (mode == ThemeMode.system) {
      return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    }
    return mode == ThemeMode.dark;
  }

  Future<void> _clearCompleted(BuildContext context) async {
    final vm = context.read<TaskViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus tugas selesai?',
      message: 'Semua tugas berstatus "Selesai" akan dihapus permanen.',
    );
    if (!ok) return;
    final count = await vm.deleteCompleted();
    messenger.showSnackBar(
      SnackBar(content: Text('$count tugas selesai dihapus')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeVm = context.watch<ThemeViewModel>();
    final taskVm = context.watch<TaskViewModel>();
    final doneCount = taskVm.countByStatus(TaskStatus.selesai);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const _Header('Tampilan'),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Mode Gelap'),
            subtitle: const Text('Gunakan tema gelap'),
            value: _isDark(context, themeVm.mode),
            onChanged: (v) =>
                themeVm.setMode(v ? ThemeMode.dark : ThemeMode.light),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('Sistem'),
                  icon: Icon(Icons.brightness_auto),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Terang'),
                  icon: Icon(Icons.light_mode),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Gelap'),
                  icon: Icon(Icons.dark_mode),
                ),
              ],
              selected: {themeVm.mode},
              onSelectionChanged: (s) => themeVm.setMode(s.first),
            ),
          ),
          const Divider(),
          const _Header('Notifikasi'),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: const Text('Kirim pengingat deadline sekarang'),
            subtitle: const Text(
                'Jadwalkan pengingat otomatis & tampilkan ringkasan deadline'),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              await NotificationService.instance.syncDeadlines(taskVm.allTasks);
              await NotificationService.instance
                  .showDeadlineSummary(taskVm.allTasks);
              messenger.showSnackBar(
                const SnackBar(
                    content: Text('Notifikasi pengingat deadline dikirim')),
              );
            },
          ),
          const Divider(),
          const _Header('Data'),
          ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: const Text('Hapus tugas yang sudah selesai'),
            subtitle: Text('$doneCount tugas selesai'),
            enabled: doneCount > 0,
            onTap: () => _clearCompleted(context),
          ),
          const Divider(),
          const _Header('Tentang Aplikasi'),
          const ListTile(
            leading: Icon(Icons.task_alt),
            title: Text(AppInfo.appName),
            subtitle:
                Text('Versi ${AppInfo.version}\n${AppInfo.description}'),
            isThreeLine: true,
          ),
          const ListTile(
            leading: Icon(Icons.groups_outlined),
            title: Text('Tim ${AppInfo.teamName}'),
            subtitle: Text(
                'Yuwand Arteta Hydri Wahyu Putra (5053251020)\nRilo Zidane Afrianta Tambunan (5053251048)'),
            isThreeLine: true,
          ),
          const ListTile(
            leading: Icon(Icons.code),
            title: Text('Teknologi'),
            subtitle: Text('Flutter • SQLite (sqflite) • Provider (MVVM)'),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
