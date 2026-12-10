import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/project_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import '../widgets/empty_state.dart';
import '../widgets/project_progress_card.dart';
import 'project_detail_screen.dart';
import 'project_form_screen.dart';

/// Halaman daftar proyek.
class ProjectListScreen extends StatelessWidget {
  const ProjectListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final projectVm = context.watch<ProjectViewModel>();
    final taskVm = context.watch<TaskViewModel>();
    final projects = projectVm.projects;

    Widget body;
    if (projectVm.isLoading && projects.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (projects.isEmpty) {
      body = const EmptyState(
        icon: Icons.folder_open,
        title: 'Belum ada proyek',
        message: 'Tekan "Proyek Baru" untuk membuat proyek pertama tim.',
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: projects.length,
        itemBuilder: (_, i) {
          final p = projects[i];
          return ProjectProgressCard(
            project: p,
            progress: taskVm.progressOf(p),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ProjectDetailScreen(projectId: p.id!),
            )),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Proyek')),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-project',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProjectFormScreen()),
        ),
        icon: const Icon(Icons.create_new_folder_outlined),
        label: const Text('Proyek Baru'),
      ),
    );
  }
}
