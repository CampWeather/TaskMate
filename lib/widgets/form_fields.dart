import 'package:material_ui/material_ui.dart';

import '../utils/app_colors.dart';
import '../utils/formatters.dart';

/// Field tanggal (opsional + jam) yang terintegrasi dengan Form & validator.
class DateField extends FormField<DateTime> {
  DateField({
    super.key,
    required String label,
    required ValueChanged<DateTime> onChanged,
    super.initialValue,
    bool withTime = false,
    IconData icon = Icons.event,
    super.validator,
  }) : super(
          builder: (field) {
            final context = field.context;
            final theme = Theme.of(context);

            Future<void> pick() async {
              final now = DateTime.now();
              final init = field.value ?? now;
              final minYear = init.year < now.year ? init.year : now.year;
              final maxYear = init.year > now.year ? init.year : now.year;

              final date = await showDatePicker(
                context: context,
                initialDate: init,
                firstDate: DateTime(minYear - 2),
                lastDate: DateTime(maxYear + 5),
                helpText: label,
              );
              if (date == null || !context.mounted) return;

              var result = DateTime(date.year, date.month, date.day);
              if (withTime) {
                final time = await showTimePicker(
                  context: context,
                  initialTime: field.value != null
                      ? TimeOfDay.fromDateTime(field.value!)
                      : const TimeOfDay(hour: 23, minute: 59),
                  helpText: 'Pilih jam',
                );
                if (!context.mounted) return;
                final t = time ?? const TimeOfDay(hour: 23, minute: 59);
                result = DateTime(
                    date.year, date.month, date.day, t.hour, t.minute);
              }
              field.didChange(result);
              onChanged(result);
            }

            final value = field.value;
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: pick,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: label,
                  prefixIcon: Icon(icon),
                  suffixIcon: const Icon(Icons.edit_calendar),
                  errorText: field.errorText,
                ),
                child: Text(
                  value == null
                      ? 'Pilih tanggal'
                      : withTime
                          ? Formatters.dateTime(value)
                          : Formatters.date(value),
                  style: value == null
                      ? theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)
                      : theme.textTheme.bodyLarge,
                ),
              ),
            );
          },
        );
}

/// Pilihan warna label dari palet.
class ColorPicker extends StatelessWidget {
  const ColorPicker({super.key, required this.selected, required this.onChanged});

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: List.generate(AppColors.palette.length, (i) {
        return InkWell(
          customBorder: const CircleBorder(),
          onTap: () => onChanged(i),
          child: CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.palette[i],
            child: i == selected
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : null,
          ),
        );
      }),
    );
  }
}

/// Dropdown sederhana yang selalu mengikuti nilai terbaru (controlled).
class LabeledDropdown<T> extends StatelessWidget {
  const LabeledDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.icon,
    this.hint,
  });

  final String label;
  final String? hint;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        prefixIcon: icon == null ? null : Icon(icon),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          isDense: true,
          hint: hint == null ? null : Text(hint!),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

/// Isi item dropdown dengan titik warna.
class ColorDotLabel extends StatelessWidget {
  const ColorDotLabel({super.key, required this.text, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (color != null) ...[
          CircleAvatar(radius: 6, backgroundColor: color),
          const SizedBox(width: 8),
        ],
        Flexible(child: Text(text, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
