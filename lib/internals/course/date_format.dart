const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// `Sep 26`
String formatShortDate(DateTime date) => '${_months[date.month - 1]} ${date.day}';

/// `Sep 26, 2026`
String formatLongDate(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}, ${date.year}';
