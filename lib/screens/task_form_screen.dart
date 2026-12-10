import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../utils/app_colors.dart';
import '../utils/formatters.dart';
import '../viewmodels/project_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/team_viewmodel.dart';
import '../widgets/form_fields.dart';
import '../widgets/team_form_dialogs.dart';

/// Halaman form tambah / edit tugas tim (dengan validasi jadwal).
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.task, this.initialProjectId});

  /// null = tugas baru.
  final Task? task;

  /// Proyek yang otomatis terpilih (saat dibuka dari Detail Proyek).
  final int? initialProjectId;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;

  int? _projectId;
  int? _divisionId;
  int? _memberId;
  DateTime? _start;
  DateTime? _deadline;
  TaskPriority _priority = TaskPriority.sedang;
  TaskStatus _status = TaskStatus.belum;
  bool _saving = false;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    final now = DateTime.now();
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _projectId = t?.projectId ?? widget.initialProjectId;
    _divisionId = t?.divisionId;
    _memberId = t?.memberId;
    _start = t?.startDate ?? DateTime(now.year, now.month, now.day);
    _deadline = t?.deadline;
    _priority = t?.priority ?? TaskPriority.sedang;
    _status = t?.status ?? TaskStatus.belum;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _addMember() async {
    final id =
        await showMemberFormDialog(context, initialDivisionId: _divisionId);
    if (id == null || !mounted) return;
    final member = context.read<TeamViewModel>().findMember(id);
    setState(() {
      _memberId = id;
      _divisionId ??= member?.divisionId;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<TaskViewModel>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);

    final task = Task(
      id: widget.task?.id,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      projectId: _projectId!,
      divisionId: _divisionId,
      memberId: _memberId,
      startDate: _start!,
      deadline: _deadline!,
      priority: _priority,
      status: _status,
      createdAt: widget.task?.createdAt ?? DateTime.now(),
    );

    try {
      if (_isEdit) {
        await vm.updateTask(task);
      } else {
        await vm.addTask(task);
      }
      messenger.showSnackBar(SnackBar(
        content: Text(_isEdit
            ? 'Tugas berhasil diperbarui'
            : 'Tugas berhasil ditambahkan'),
      ));
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final projectVm = context.watch<ProjectViewModel>();
    final teamVm = context.watch<TeamViewModel>();

    final projects = projectVm.projects;
    final divisions = teamVm.divisions;
    final members = teamVm.membersOfDivision(_divisionId);
    final project = projectVm.findById(_projectId);

    final projectValue =
        projects.any((p) => p.id == _projectId) ? _projectId : null;
    final divisionValue =
        divisions.any((d) => d.id == _divisionId) ? _divisionId : null;
    final memberValue =
        members.any((m) => m.id == _memberId) ? _memberId : null;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Tugas' : 'Tambah Tugas')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ---------- Judul ----------
            TextFormField(
              controller: _titleCtrl,
              maxLength: 100,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Judul tugas *',
                hintText: 'Contoh: Buat endpoint login',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.isEmpty) return 'Judul tugas wajib diisi';
                if (value.length < 3) return 'Judul minimal 3 karakter';
                return null;
              },
            ),
            const SizedBox(height: 8),

            // ---------- Proyek ----------
            DropdownButtonFormField<int>(
              key: ValueKey('project-$projectValue'),
              initialValue: projectValue,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Proyek *',
                prefixIcon: Icon(Icons.folder_outlined),
              ),
              hint: const Text('Pilih proyek'),
              items: [
                for (final p in projects)
                  DropdownMenuItem<int>(
                    value: p.id!,
                    child: ColorDotLabel(
                        text: p.name, color: AppColors.pick(p.colorIndex)),
                  ),
              ],
              onChanged: (v) => setState(() => _projectId = v),
              validator: (v) => v == null ? 'Pilih proyek' : null,
            ),
            if (project != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Text(
                  'Periode proyek: ${Formatters.range(project.startDate, project.endDate)}',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            const SizedBox(height: 16),

            // ---------- Divisi ----------
            DropdownButtonFormField<int>(
              key: ValueKey('division-$divisionValue'),
              initialValue: divisionValue,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Divisi *',
                prefixIcon: Icon(Icons.account_tree_outlined),
              ),
              hint: const Text('Pilih divisi'),
              items: [
                for (final d in divisions)
                  DropdownMenuItem<int>(
                    value: d.id!,
                    child: ColorDotLabel(
                        text: d.name, color: AppColors.pick(d.colorIndex)),
                  ),
              ],
              onChanged: (v) => setState(() {
                _divisionId = v;
                // PIC harus anggota divisi yang dipilih.
                final m = teamVm.findMember(_memberId);
                if (m != null && m.divisionId != v) _memberId = null;
              }),
              validator: (v) => v == null ? 'Pilih divisi' : null,
            ),
            const SizedBox(height: 16),

            // ---------- PIC ----------
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    key: ValueKey('member-$_divisionId-$memberValue'),
                    initialValue: memberValue,
                    isExpanded: true,
                    hint: const Text('Belum ditentukan'),
                    decoration: const InputDecoration(
                      labelText: 'PIC (penanggung jawab)',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(
                          value: null, child: Text('Belum ditentukan')),
                      for (final m in members)
                        DropdownMenuItem<int?>(
                          value: m.id,
                          child: Text(
                            m.role.isEmpty ? m.name : '${m.name} — ${m.role}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) => setState(() => _memberId = v),
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: IconButton.filledTonal(
                    tooltip: 'Tambah anggota',
                    icon: const Icon(Icons.person_add_alt),
                    onPressed: _addMember,
                  ),
                ),
              ],
            ),
            if (_divisionId != null && members.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Text('Divisi ini belum punya anggota.',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              ),
            const SizedBox(height: 16),

            // ---------- Jadwal ----------
            DateField(
              label: 'Tanggal mulai *',
              icon: Icons.play_circle_outline,
              initialValue: _start,
              onChanged: (d) => setState(() => _start = d),
              validator: (_) =>
                  _start == null ? 'Tanggal mulai wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            DateField(
              label: 'Deadline *',
              withTime: true,
              initialValue: _deadline,
              onChanged: (d) => setState(() => _deadline = d),
              validator: (_) {
                if (_deadline == null) return 'Deadline wajib diisi';
                if (_start != null && _deadline!.isBefore(_start!)) {
                  return 'Deadline tidak boleh sebelum tanggal mulai';
                }
                if (project != null &&
                    _deadline!.isAfter(project.endOfLastDay)) {
                  return 'Melewati deadline proyek '
                      '(${Formatters.date(project.endDate)})';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // ---------- Deskripsi ----------
            TextFormField(
              controller: _descCtrl,
              minLines: 3,
              maxLines: 5,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Deskripsi (opsional)',
                hintText: 'Detail pekerjaan, kriteria selesai, link, dll.',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),

            // ---------- Prioritas ----------
            Text('Prioritas', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<TaskPriority>(
              showSelectedIcon: false,
              segments: TaskPriority.values
                  .map((p) => ButtonSegment<TaskPriority>(
                        value: p,
                        label: Text(p.label),
                        icon: Icon(Icons.flag, color: AppColors.priority(p)),
                      ))
                  .toList(),
              selected: {_priority},
              onSelectionChanged: (s) => setState(() => _priority = s.first),
            ),
            const SizedBox(height: 16),

            // ---------- Status ----------
            Text('Status', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<TaskStatus>(
              showSelectedIcon: false,
              segments: TaskStatus.values
                  .map((s) => ButtonSegment<TaskStatus>(
                        value: s,
                        label: Text(s.label),
                        icon: Icon(AppColors.statusIcon(s)),
                      ))
                  .toList(),
              selected: {_status},
              onSelectionChanged: (s) => setState(() => _status = s.first),
            ),
            const SizedBox(height: 28),

            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                backgroundColor: scheme.primary,
                foregroundColor: scheme.onPrimary,
              ),
              icon: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Tugas'),
            ),
          ],
        ),
      ),
    );
  }
}
