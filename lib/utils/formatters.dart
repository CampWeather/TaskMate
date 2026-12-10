import 'package:intl/intl.dart';

/// Format tanggal berbahasa Indonesia.
class Formatters {
  Formatters._();

  static final _dateTime = DateFormat('EEEE, d MMM yyyy • HH:mm', 'id_ID');
  static final _short = DateFormat('d MMM, HH:mm', 'id_ID');
  static final _date = DateFormat('d MMM yyyy', 'id_ID');
  static final _dayMonth = DateFormat('d MMM', 'id_ID');

  static String dateTime(DateTime d) => _dateTime.format(d);
  static String shortDateTime(DateTime d) => _short.format(d);
  static String date(DateTime d) => _date.format(d);

  /// Contoh: "1 Des – 20 Des 2026".
  static String range(DateTime start, DateTime end) {
    if (start.year == end.year) {
      return '${_dayMonth.format(start)} – ${_date.format(end)}';
    }
    return '${_date.format(start)} – ${_date.format(end)}';
  }

  /// Untuk deadline tugas (dengan jam). Contoh: "3 hari lagi", "Lewat 2 jam".
  static String relative(DateTime deadline) {
    final diff = deadline.difference(DateTime.now());
    if (diff.isNegative) {
      final d = diff.abs();
      if (d.inDays > 0) return 'Lewat ${d.inDays} hari';
      if (d.inHours > 0) return 'Lewat ${d.inHours} jam';
      return 'Lewat ${d.inMinutes} menit';
    }
    if (diff.inDays > 0) return '${diff.inDays} hari lagi';
    if (diff.inHours > 0) return '${diff.inHours} jam lagi';
    return '${diff.inMinutes} menit lagi';
  }

  /// Untuk tanggal akhir proyek (per hari).
  static String daysLeft(DateTime end) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final e = DateTime(end.year, end.month, end.day);
    final d = e.difference(today).inDays;
    if (d > 0) return '$d hari lagi';
    if (d == 0) return 'Berakhir hari ini';
    return 'Lewat ${-d} hari';
  }
}
