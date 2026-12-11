import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'data/notification_service.dart';
import 'screens/main_shell.dart';
import 'utils/app_theme.dart';
import 'viewmodels/project_viewmodel.dart';
import 'viewmodels/task_viewmodel.dart';
import 'viewmodels/team_viewmodel.dart';
import 'viewmodels/theme_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  final themeViewModel = ThemeViewModel();
  await themeViewModel.load();
  await NotificationService.instance.init();

  runApp(TaskMateApp(themeViewModel: themeViewModel));
}

class TaskMateApp extends StatelessWidget {
  const TaskMateApp({super.key, this.themeViewModel});

  final ThemeViewModel? themeViewModel;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeViewModel>(
          create: (_) => themeViewModel ?? ThemeViewModel(),
        ),
        ChangeNotifierProvider<ProjectViewModel>(
          create: (_) => ProjectViewModel()..loadProjects(),
        ),
        ChangeNotifierProvider<TeamViewModel>(
          create: (_) => TeamViewModel()..loadAll(),
        ),
        ChangeNotifierProvider<TaskViewModel>(
          create: (_) => TaskViewModel()..loadTasks(),
        ),
      ],
      child: Consumer<ThemeViewModel>(
        builder: (context, theme, _) => MaterialApp(
          title: 'TaskMate',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: theme.mode,
          home: const MainShell(),
        ),
      ),
    );
  }
}
