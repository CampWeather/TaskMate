import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../viewmodels/project_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import '../widgets/form_fields.dart';

/// Halaman form tambah / edit proyek.
class ProjectFormScreen extends StatefulWidget {
  const ProjectFormScreen({super.key, this.project});

  final Project? project;

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  DateTime? _start;
  DateTime? _end;
  int _colorIndex = 0;
  bool _saving = false;

  bool get _isEdit => widget.project != null;

  @override
  void initState() {
    super.initState();
    final p = widget.project;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    final now = DateTime.now();
    _start = p?.startDate ?? DateTime(now.year, now.month, now.day);
    _end = p?.endDate;
    _colorIndex = p?.colorIndex ?? 0;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final projectVm = context.read<ProjectViewModel>();
    final taskVm = context.read<TaskViewModel>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);

    final project = Project(
      id: widget.project?.id,
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      startDate: _start!,
      endDate: _end!,
      colorIndex: _colorIndex,
      createdAt: widget.project?.createdAt ?? DateTime.now(),
    );

    try {
      if (_isEdit) {
        await projectVm.updateProject(project);
        await taskVm.loadTasks(); // nama/warna proyek di daftar tugas ikut berubah
      } else {
        await projectVm.addProject(project);
      }
      messenger.showSnackBar(SnackBar(
          content:
              Text(_isEdit ? 'Proyek diperbarui' : 'Proyek berhasil dibuat')));
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectVm = context.watch<ProjectViewModel>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Proyek' : 'Proyek Baru')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              maxLength: 60,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama proyek *',
                hintText: 'Contoh: Aplikasi Kasir v1',
                prefixIcon: Icon(Icons.folder_outlined),
              ),
              validator: (v) {
                final name = v?.trim() ?? '';
                if (name.isEmpty) return 'Nama proyek wajib diisi';
                if (name.length < 3) return 'Nama minimal 3 karakter';
                if (projectVm.isNameTaken(name,
                    exceptId: widget.project?.id)) {
                  return 'Nama proyek sudah dipakai';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descCtrl,
              minLines: 2,
              maxLines: 4,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Deskripsi / tujuan proyek (opsional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),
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
              label: 'Deadline proyek *',
              icon: Icons.flag_circle_outlined,
              initialValue: _end,
              onChanged: (d) => setState(() => _end = d),
              validator: (_) {
                if (_end == null) return 'Deadline proyek wajib diisi';
                if (_start != null && _end!.isBefore(_start!)) {
                  return 'Deadline tidak boleh sebelum tanggal mulai';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            Text('Warna label', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            ColorPicker(
              selected: _colorIndex,
              onChanged: (i) => setState(() => _colorIndex = i),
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
              label: Text(_isEdit ? 'Simpan Perubahan' : 'Buat Proyek'),
            ),
          ],
        ),
      ),
    );
  }
}
