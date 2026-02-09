import 'package:flutter/material.dart';

import '../models/city_suggestion.dart';

class SuggestionsList extends StatelessWidget {
  const SuggestionsList({
    super.key,
    required this.suggestions,
    required this.query,
    required this.selectedCity,
    required this.showLocationRow,
    required this.onUseCurrentLocation,
    required this.onSelectSuggestion,
  });

  final List<CitySuggestion> suggestions;
  final String query;
  final CitySuggestion? selectedCity;
  final bool showLocationRow;
  final VoidCallback? onUseCurrentLocation;
  final ValueChanged<CitySuggestion> onSelectSuggestion;

  @override
  Widget build(BuildContext context) {
    final int listItemCount = suggestions.length + (showLocationRow ? 1 : 0);
    return Material(
      elevation: 1,
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ListView.separated(
          key: const Key('suggestion-list'),
          padding: EdgeInsets.zero,
          itemCount: listItemCount,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            if (showLocationRow && index == 0) {
              return Semantics(
                label: 'Use current location',
                button: true,
                child: ListTile(
                  key: const Key('use-current-location'),
                  leading: const Icon(Icons.my_location),
                  title: const Text('Use current location'),
                  onTap: onUseCurrentLocation,
                ),
              );
            }
            final suggestionIndex = index - (showLocationRow ? 1 : 0);
            final item = suggestions[suggestionIndex];
            final isSelected = selectedCity != null && selectedCity!.id == item.id;
            final subtitleParts = [
              if (item.admin1 != null && item.admin1!.isNotEmpty) item.admin1!,
              if (item.country != null && item.country!.isNotEmpty) item.country!,
            ];
            final subtitle = subtitleParts.join(', ');
            return Semantics(
              selected: isSelected,
              label: subtitle.isEmpty ? item.name : '${item.name}, $subtitle',
              child: ListTile(
                leading: const Icon(Icons.location_on),
                title: _SuggestionTitle(text: item.name, query: query),
                subtitle: subtitle.isEmpty ? null : Text(subtitle),
                selected: isSelected,
                selectedTileColor:
                    Theme.of(context).colorScheme.primary.withOpacity(0.08),
                trailing: isSelected
                    ? Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () => onSelectSuggestion(item),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SuggestionTitle extends StatelessWidget {
  const _SuggestionTitle({
    required this.text,
    required this.query,
  });

  final String text;
  final String query;

  @override
  Widget build(BuildContext context) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return Text(text);
    }
    final lowerText = text.toLowerCase();
    final lowerQuery = trimmed.toLowerCase();
    if (!lowerText.contains(lowerQuery)) {
      return Text(text);
    }

    final baseStyle = DefaultTextStyle.of(context).style;
    final highlightStyle = baseStyle.copyWith(
      fontWeight: FontWeight.w700,
      color: Theme.of(context).colorScheme.primary.withOpacity(0.85),
    );

    return RichText(
      text: TextSpan(
        children: _buildHighlightedSpans(
          text: text,
          query: trimmed,
          baseStyle: baseStyle,
          highlightStyle: highlightStyle,
        ),
      ),
    );
  }

  List<TextSpan> _buildHighlightedSpans({
    required String text,
    required String query,
    required TextStyle baseStyle,
    required TextStyle highlightStyle,
  }) {
    if (query.isEmpty) {
      return [TextSpan(text: text, style: baseStyle)];
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final spans = <TextSpan>[];

    var start = 0;
    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index < 0) {
        if (start < text.length) {
          spans.add(TextSpan(text: text.substring(start), style: baseStyle));
        }
        break;
      }
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index), style: baseStyle));
      }
      spans.add(TextSpan(
        text: text.substring(index, index + query.length),
        style: highlightStyle,
      ));
      start = index + query.length;
    }

    return spans;
  }
}
