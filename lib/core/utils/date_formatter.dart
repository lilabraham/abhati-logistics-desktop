class DateFormatter {
  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  static String short(DateTime d) => '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]}, ${d.year}';
}