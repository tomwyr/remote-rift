import 'package:flutter/material.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

import '../../../i18n/strings.g.dart';
import '../app_search_field.dart';
import '../layout.dart';
import 'picker_entry.dart';

typedef PickerEntriesBuilder<T> = List<PickerEntry<T>> Function(String query);

class const PickerSheet<T>({
  super.key,
  required final PickerEntriesBuilder<T> entriesBuilder,
  required final ValueChanged<T> onSelected,
  final bool submitting = false,
  final String? failureMessage,
  final bool showSearch = true,
}) extends StatefulWidget {
  @override
  State<PickerSheet<T>> createState() => _PickerSheetState<T>();
}

class _PickerSheetState<T> extends State<PickerSheet<T>> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final entries = widget.entriesBuilder(_query);

    return Column(
      crossAxisAlignment: .start,
      children: [
        if (widget.submitting) ...[
          const LinearProgressIndicator(),
          const SizedBox(height: 12),
        ],
        if (widget.failureMessage case var message?) ...[
          Row(
            children: [
              const Icon(Icons.error_outline),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (widget.showSearch) ...[
          AppSearchField(
            labelText: t.picker.searchLabel,
            hintText: t.picker.search,
            enabled: !widget.submitting,
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 8),
        ],
        Expanded(
          child: _EntryList(
            entries: entries,
            submitting: widget.submitting,
            onSelected: widget.onSelected,
          ),
        ),
      ],
    );
  }
}

class const _EntryList<T>({
  required final List<PickerEntry<T>> entries,
  required final bool submitting,
  required final ValueChanged<T> onSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Center(child: Text(t.picker.noSearchResults));
    }

    return ListView.builder(
      padding: .zero,
      itemCount: entries.length,
      itemBuilder: (_, index) => switch (entries[index]) {
        Section<T> section => _SectionEntry(section: section),
        Option<T> option => _OptionEntry(
          option: option,
          submitting: submitting,
          onSelected: onSelected,
        ),
      },
    );
  }
}

class const _SectionEntry<T>({
  required final Section<T> section,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.remoteRiftTheme.colorScheme;

    return Padding(
      padding: const .only(top: 12, bottom: 4),
      child: Row(
        children: [
          Text(
            section.title,
            style: theme.textTheme.labelLarge?.copyWith(color: colors.navy),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}

class const _OptionEntry<T>({
  required final Option<T> option,
  required final bool submitting,
  required final ValueChanged<T> onSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = option.enabled && !submitting;
    final secondaryLabel = option.secondaryLabel;
    final secondaryColor = enabled && secondaryLabel != null
        ? context.remoteRiftTheme.colorScheme.mutedNavy
        : theme.disabledColor;

    return Column(
      mainAxisSize: .min,
      children: [
        ListTile(
          key: ValueKey(option.value),
          enabled: enabled,
          onTap: () => onSelected(option.value),
          selected: option.selected,
          title: Text.rich(
            TextSpan(
              text: option.label,
              children: [
                if (secondaryLabel != null)
                  TextSpan(
                    text: '  $secondaryLabel',
                    style: theme.textTheme.labelLarge?.copyWith(color: secondaryColor),
                  ),
              ],
            ),
          ),
          trailing: option.selected ? const Icon(Icons.check) : null,
        ),
        if (option.showDivider) const AppListDivider(endIndent: 0),
      ],
    );
  }
}
