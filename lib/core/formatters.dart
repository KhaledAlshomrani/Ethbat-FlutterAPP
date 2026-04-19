String formatTimestamp(DateTime? value) {
  if (value == null) {
    return "--";
  }

  final local = value.toLocal();
  final month = local.month.toString().padLeft(2, "0");
  final day = local.day.toString().padLeft(2, "0");
  final hour = local.hour.toString().padLeft(2, "0");
  final minute = local.minute.toString().padLeft(2, "0");

  return "${local.year}-$month-$day $hour:$minute";
}

String shortValue(String? value, {int head = 8, int tail = 6}) {
  if (value == null || value.isEmpty) {
    return "--";
  }
  if (value.length <= head + tail + 3) {
    return value;
  }
  return "${value.substring(0, head)}...${value.substring(value.length - tail)}";
}
