import 'package:intl/intl.dart';

final _dateTimeFormat = DateFormat('d MMM y, HH:mm', 'id_ID');

String formatDateTime(DateTime dateTime) => _dateTimeFormat.format(dateTime.toLocal());
