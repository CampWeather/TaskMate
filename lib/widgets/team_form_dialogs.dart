import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/division.dart';
import '../models/member.dart';
import '../utils/app_colors.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/team_viewmodel.dart';
import 'form_fields.dart';

Future<int?> showDivisionFormDialog(BuildContext context, {Division? division}) {
  return showDialog<int>(
    context: context,
    builder: (_) => DivisionFormDialog(division: division),
  );
}

Future<int?> showMemberFormDialog(BuildContext context,
    {Member? member, int? initialDivisionId}) {
  return showDialog<int>(
    context: context,
    builder: (_) =>
        MemberFormDialog(member: member, initialDivisionId: initialDivisionId),
  );
}

// =====================================================================
// Form Divisi
// =====================================================================
class DivisionFormDialog extends StatefulWidget {
  const DivisionFormDialog({super.key, this.division});

  final Division? division;

  @override
  State<DivisionFormDialog> createState() => _DivisionFormDialogState();
}

class _DivisionFormDialogState extends State<DivisionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl =
      TextEditingController(text: widget.division?.name ?? '');
  late int _colorIndex = widget.division?.colorIndex ?? 0;
  bool _saving = false;

  bool get _isEdit => widget.division != null;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final teamVm = context.read<TeamViewModel>();
    final taskVm = context.read<TaskViewModel>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);

    final division = Division(
      id: widget.division?.id,
      name: _nameCtrl.text.trim(),
      colorIndex: _colorIndex,
    );
    try {
      final int id;
      if (_isEdit) {
        await teamVm.updateDivision(division);
        await taskVm.loadTasks();
        id = division.id!;
      } else {
        id = await teamVm.addDivision(division);
      }
      navigator.pop(id);
      messenger.showSnackBar(SnackBar(
          content: Text(_isEdit
              ? 'Divisi diperbarui'
              : 'Divisi "${division.name}" ditambahkan')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final teamVm = context.watch<TeamViewModel>();
    return AlertDialog(
      title: Text(_isEdit ? 'Edit Divisi' : 'Tambah Divisi'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameCtrl,
                autofocus: !_isEdit,
                maxLength: 40,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama divisi *',
                  hintText: 'Contoh: Backend',
                ),
                validator: (v) {
                  final name = v?.trim() ?? '';
                  if (name.isEmpty) return 'Nama divisi wajib diisi';
                  if (teamVm.isDivisionNameTaken(name,
                      exceptId: widget.division?.id)) {
                    return 'Divisi sudah ada';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Text('Warna label',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              ColorPicker(
                selected: _colorIndex,
                onChanged: (i) => setState(() => _colorIndex = i),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

// =====================================================================
// Form Anggota
// =====================================================================
class MemberFormDialog extends StatefulWidget {
  const MemberFormDialog({super.key, this.member, this.initialDivisionId});

  final Member? member;
  final int? initialDivisionId;

  @override
  State<MemberFormDialog> createState() => _MemberFormDialogState();
}

class _MemberFormDialogState extends State<MemberFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl =
      TextEditingController(text: widget.member?.name ?? '');
  late final TextEditingController _roleCtrl =
      TextEditingController(text: widget.member?.role ?? '');
  late int? _divisionId = widget.member?.divisionId ?? widget.initialDivisionId;
  bool _saving = false;

  bool get _isEdit => widget.member != null;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final teamVm = context.read<TeamViewModel>();
    final taskVm = context.read<TaskViewModel>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);

    final member = Member(
      id: widget.member?.id,
      name: _nameCtrl.text.trim(),
      role: _roleCtrl.text.trim(),
      divisionId: _divisionId,
    );
    try {
      final int id;
      if (_isEdit) {
        await teamVm.updateMember(member);
        await taskVm.loadTasks();
        id = member.id!;
      } else {
        id = await teamVm.addMember(member);
      }
      navigator.pop(id);
      messenger.showSnackBar(SnackBar(
          content: Text(_isEdit
              ? 'Data anggota diperbarui'
              : '${member.name} ditambahkan ke tim')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final teamVm = context.watch<TeamViewModel>();
    final divisions = teamVm.divisions;
    final divisionValue =
        divisions.any((d) => d.id == _divisionId) ? _divisionId : null;

    return AlertDialog(
      title: Text(_isEdit ? 'Edit Anggota' : 'Tambah Anggota'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                autofocus: !_isEdit,
                maxLength: 50,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nama anggota *'),
                validator: (v) {
                  final name = v?.trim() ?? '';
                  if (name.isEmpty) return 'Nama wajib diisi';
                  if (name.length < 2) return 'Nama minimal 2 karakter';
                  if (teamVm.isMemberNameTaken(name,
                      exceptId: widget.member?.id)) {
                    return 'Nama anggota sudah terdaftar';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _roleCtrl,
                maxLength: 50,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Peran (opsional)',
                  hintText: 'Contoh: Flutter Developer',
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: divisionValue,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Divisi *'),
                hint: Text(divisions.isEmpty
                    ? 'Buat divisi terlebih dahulu'
                    : 'Pilih divisi'),
                items: [
                  for (final d in divisions)
                    DropdownMenuItem<int>(
                      value: d.id!,
                      child: ColorDotLabel(
                          text: d.name, color: AppColors.pick(d.colorIndex)),
                    ),
                ],
                onChanged: (v) => setState(() => _divisionId = v),
                validator: (v) => v == null ? 'Pilih divisi' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
