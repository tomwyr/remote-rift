sealed class PickerEntry<T>;

class Section<T>({
  required final String title,
}) extends PickerEntry<T>;

class Option<T>({
  required final T value,
  required final String label,
  final String? secondaryLabel,
  final bool enabled = true,
  final bool selected = false,
  final bool showDivider = false,
}) extends PickerEntry<T>;
