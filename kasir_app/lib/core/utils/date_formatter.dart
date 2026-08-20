import 'package:intl/intl.dart';

final _dateTimeFormat = DateFormat('d MMM y, HH:mm', 'id_ID');
final _dateFormat = DateFormat('d MMM y', 'id_ID');
final _dayDateFormat = DateFormat('EEEE, d MMMM y', 'id_ID');
final _timeFormat = DateFormat('HH:mm', 'id_ID');

String formatDateTime(DateTime dateTime) => _dateTimeFormat.format(dateTime.toLocal());

String formatDate(DateTime date) => _dateFormat.format(date.toLocal());

String formatDayDate(DateTime date) => _dayDateFormat.format(date);

String formatTime(DateTime dateTime) => _timeFormat.format(dateTime.toLocal());
