/// Calendar days are UTC midnights, so adding and subtracting days is exact.
DateTime get today {
  final now = DateTime.now();
  return DateTime.utc(now.year, now.month, now.day);
}

DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

DateTime addDays(DateTime d, int days) => DateTime.utc(d.year, d.month, d.day + days);

String isoDate(DateTime d) => d.toIso8601String().substring(0, 10);

DateTime parseDate(String s) => DateTime.parse('${s}T00:00:00Z');

/// [to] is the return day. It is not charged and is free for the next renter.
class Period {
  const Period(this.from, this.to);
  final DateTime from;
  final DateTime to;

  int get days => to.difference(from).inDays;
  bool contains(DateTime d) => !d.isBefore(from) && d.isBefore(to);
  bool overlaps(Period o) => from.isBefore(o.to) && o.from.isBefore(to);
}
