import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/division.dart';
import '../models/member.dart';
import '../utils/app_colors.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/team_viewmodel.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/team_form_dialogs.dart';
import 'member_tasks_screen.dart';

/// Halaman Tim: tab Anggota dan tab Divisi.
class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this)
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onMembers = _tab.index == 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tim'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(icon: Icon(Icons.person_outline), text: 'Anggota'),
            Tab(icon: Icon(Icons.account_tree_outlined), text: 'Divisi'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: const [_MembersTab(), _DivisionsTab()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-team',
        onPressed: () => onMembers
            ? showMemberFormDialog(context)
            : showDivisionFormDialog(context),
        icon: Icon(onMembers ? Icons.person_add_alt : Icons.add),
        label: Text(onMembers ? 'Anggota' : 'Divisi'),
      ),
    );
  }
}

// =====================================================================
// Tab Anggota
// =====================================================================
class _MembersTab extends StatelessWidget {
  const _MembersTab();

  Future<void> _delete(BuildContext context, Member m) async {
    final teamVm = context.read<TeamViewModel>();
    final taskVm = context.read<TaskViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus anggota?',
      message: '${m.name} akan dihapus dari tim. Tugas miliknya tetap ada, '
          'tetapi PIC-nya dikosongkan.',
    );
    if (!ok) return;
    await teamVm.deleteMember(m.id!);
    await taskVm.loadTasks();
    messenger.showSnackBar(SnackBar(content: Text('${m.name} dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    final teamVm = context.watch<TeamViewModel>();
    final taskVm = context.watch<TaskViewModel>();
    final members = teamVm.members;

    if (teamVm.isLoading && members.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (members.isEmpty) {
      return const EmptyState(
        icon: Icons.group_add_outlined,
        title: 'Belum ada anggota',
        message: 'Tambahkan anggota tim agar tugas bisa diberikan ke PIC.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: members.length,
      itemBuilder: (_, i) {
        final m = members[i];
        final tasks = taskVm.tasksOfMember(m.id!);
        final active = tasks.where((t) => !t.isDone).length;
        final overdue = tasks.where((t) => t.isOverdue).length;
        final info = [
          if (m.role.isNotEmpty) m.role,
          m.divisionName ?? 'Tanpa divisi',
        ].join(' • ');

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.pick(m.divisionColor),
              foregroundColor: Colors.white,
              child: Text(m.initials),
            ),
            title: Text(m.name,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              '$info\n$active tugas aktif'
              '${overdue > 0 ? ' • $overdue terlambat' : ''}',
            ),
            isThreeLine: true,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => MemberTasksScreen(memberId: m.id!),
            )),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  showMemberFormDialog(context, member: m);
                } else {
                  _delete(context, m);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Edit'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete_outline),
                    title: Text('Hapus'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// =====================================================================
// Tab Divisi
// =====================================================================
class _DivisionsTab extends StatelessWidget {
  const _DivisionsTab();

  Future<void> _delete(BuildContext context, Division d) async {
    final teamVm = context.read<TeamViewModel>();
    final taskVm = context.read<TaskViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus divisi?',
      message: 'Divisi "${d.name}" akan dihapus. Anggota dan tugasnya tetap '
          'ada, tetapi tanpa divisi.',
    );
    if (!ok) return;
    await teamVm.deleteDivision(d.id!);
    await taskVm.loadTasks();
    messenger.showSnackBar(SnackBar(content: Text('Divisi "${d.name}" dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    final teamVm = context.watch<TeamViewModel>();
    final taskVm = context.watch<TaskViewModel>();
    final divisions = teamVm.divisions;

    if (divisions.isEmpty) {
      return const EmptyState(
        icon: Icons.account_tree_outlined,
        title: 'Belum ada divisi',
        message: 'Buat divisi seperti Frontend, Backend, atau Design.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: divisions.length,
      itemBuilder: (_, i) {
        final d = divisions[i];
        final memberCount = teamVm.membersOfDivision(d.id).length;
        final tasks = taskVm.tasksOfDivision(d.id!);
        final done = tasks.where((t) => t.isDone).length;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.pick(d.colorIndex),
              foregroundColor: Colors.white,
              child: const Icon(Icons.account_tree, size: 20),
            ),
            title: Text(d.name,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
                '$memberCount anggota • $done/${tasks.length} tugas selesai'),
            onTap: () => showDivisionFormDialog(context, division: d),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  showDivisionFormDialog(context, division: d);
                } else if (value == 'add-member') {
                  showMemberFormDialog(context, initialDivisionId: d.id);
                } else {
                  _delete(context, d);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'add-member',
                  child: ListTile(
                    leading: Icon(Icons.person_add_alt),
                    title: Text('Tambah anggota'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Edit'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete_outline),
                    title: Text('Hapus'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
