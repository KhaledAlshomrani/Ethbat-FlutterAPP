// Formats DateTime into a readable string
String formatTimestamp(DateTime? value) {

  // If value is null, return placeholder
  if (value == null) {
    return "--";
  }

  // Convert time to local device timezone
  final local = value.toLocal();

  // Convert month to 2 digits (example: 5 -> 05)
  final month = local.month.toString().padLeft(2, "0");

  // Convert day to 2 digits
  final day = local.day.toString().padLeft(2, "0");

  // Convert hour to 2 digits
  final hour = local.hour.toString().padLeft(2, "0");

  // Convert minute to 2 digits
  final minute = local.minute.toString().padLeft(2, "0");

  // Return formatted date and time
  // Example: 2026-05-18 14:30
  return "${local.year}-$month-$day $hour:$minute";
}

// Shortens long text values for display
String shortValue(String? value, {int head = 8, int tail = 6}) {

  // If value is null or empty, return placeholder
  if (value == null || value.isEmpty) {
    return "--";
  }

  // If text is already short enough, return it بالكامل
  if (value.length <= head + tail + 3) {
    return value;
  }

  // Keep beginning and end of the string
  // Add "..." in the middle
  // Example:
  // abcdefgh123456789 -> abcdefgh...456789
  return "${value.substring(0, head)}...${value.substring(value.length - tail)}";
}
