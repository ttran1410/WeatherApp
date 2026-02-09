import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/current_conditions_controller.dart';
import '../controllers/daily_forecast_controller.dart';
import '../controllers/location_controller.dart';
import '../models/city_suggestion.dart';
import '../models/current_conditions.dart';
import '../services/api_client.dart';
import '../ui/app_assets.dart';
import '../ui/daily_forecast_section.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.api,
    required this.currentConditionsApi,
    this.dailyForecastApi,
    required this.locationController,
    this.onSelected,
    this.onUseCurrentLocation,
  });

  final CitySearchApi api;
  final CurrentConditionsApi currentConditionsApi;
  /// DailyForecastApi is required if daily forecast functionality is needed.
  final DailyForecastApi? dailyForecastApi;
  final LocationController locationController;
  final ValueChanged<CitySuggestion>? onSelected;
  final VoidCallback? onUseCurrentLocation;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late final CurrentConditionsController _conditionsController;
  DailyForecastController? _dailyForecastController;
  Timer? _debounce;
  int _requestId = 0;

  String _query = '';
  bool _isLoading = false;
  String? _errorMessage;
  List<CitySuggestion> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _conditionsController =
        CurrentConditionsController(api: widget.currentConditionsApi);
    // Only use the explicitly provided DailyForecastApi.
    if (widget.dailyForecastApi != null) {
      _dailyForecastController = DailyForecastController(api: widget.dailyForecastApi!);
    }
    // If daily forecast is required but not provided, assert for clarity.
    // assert(widget.dailyForecastApi != null, 'DailyForecastApi must be provided for daily forecast functionality.');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _conditionsController.dispose();
    _dailyForecastController?.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _clearQuery() {
    _debounce?.cancel();
    _controller.clear();
    setState(() {
      _query = '';
      _suggestions = [];
      _isLoading = false;
      _errorMessage = null;
    });
    widget.locationController.clearSelection();
    _conditionsController.clear();
    _dailyForecastController?.clear();
  }

  void _onQueryChanged(String value) {
    final trimmed = value.trim();
    setState(() {
      _query = value;
      _errorMessage = null;
    });
    widget.locationController.clearSelection();
    _conditionsController.clear();
    _dailyForecastController?.clear();

    _debounce?.cancel();

    if (trimmed.length < 2) {
      setState(() {
        _suggestions = [];
        _isLoading = false;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 300), () {
      _search(trimmed);
    });
  }

  Future<void> _search(String query) async {
    final int requestId = ++_requestId;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await widget.api.searchCity(query);
      if (!mounted || requestId != _requestId) {
        return;
      }
      setState(() {
        _suggestions = results;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || requestId != _requestId) {
        return;
      }
      setState(() {
        _suggestions = [];
        _isLoading = false;
        _errorMessage = 'Unable to load suggestions';
      });
    }
  }

  void _selectSuggestion(CitySuggestion suggestion) {
    setState(() {
      _query = suggestion.name;
      _suggestions = [];
      _controller.text = suggestion.name;
      _errorMessage = null;
    });
    widget.locationController.setSelectedCity(suggestion);
    _conditionsController.loadForCity(suggestion);
    _dailyForecastController?.loadForCity(suggestion);
    widget.onSelected?.call(suggestion);
  }

  Widget _buildStateIllustration({
    required IconData icon,
    required String message,
    Widget? illustration,
    String? actionLabel,
    VoidCallback? onAction,
    Widget? indicator,
  }) {
    final color = Theme.of(context).colorScheme.onSurface.withOpacity(0.7);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (illustration != null) ...[
              SizedBox(
                width: 120,
                height: 120,
                child: illustration,
              ),
              const SizedBox(height: 12),
            ],
            Icon(icon, size: 56, color: color),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: color),
            ),
            if (indicator != null) ...[
              const SizedBox(height: 12),
              indicator,
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: onAction,
                child: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return _buildStateIllustration(
      icon: Icons.cloud,
      message: 'Fetching suggestions…',
      indicator: const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _buildErrorState() {
    return _buildStateIllustration(
      icon: Icons.cloud_off,
      message: _errorMessage ?? 'Unable to load suggestions',
      illustration: Image.asset(AppAssets.errorState, fit: BoxFit.contain),
      actionLabel: 'Retry',
      onAction: () {
        final trimmed = _query.trim();
        if (trimmed.length < 2) {
          return;
        }
        _debounce?.cancel();
        _search(trimmed);
      },
    );
  }

  Widget _buildEmptyState() {
    return _buildStateIllustration(
      icon: Icons.search,
      message: 'No results. Try another city or spelling.',
      illustration: Image.asset(AppAssets.emptyState, fit: BoxFit.contain),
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

  Widget _buildSuggestionTitle(BuildContext context, String text, String query) {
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

  bool _shouldShowNoResults() {
    // When a city is selected, keep the empty-state hidden to avoid showing
    // "No results" for a valid selection after the list is cleared.
    final selected = widget.locationController.selectedCity;
    return selected == null &&
        _query.trim().length >= 2 &&
        _suggestions.isEmpty &&
        !_isLoading &&
        _errorMessage == null;
  }

  String _weatherSummary(int code) {
    if (code == 0) return 'Clear sky';
    if (code >= 1 && code <= 3) return 'Partly cloudy';
    if (code >= 45 && code <= 48) return 'Fog';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Rain showers';
    if (code >= 95 && code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }

  IconData _weatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code >= 1 && code <= 3) return Icons.cloud;
    if (code >= 45 && code <= 48) return Icons.foggy;
    if (code >= 51 && code <= 57) return Icons.grain;
    if (code >= 61 && code <= 67) return Icons.umbrella;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 80 && code <= 82) return Icons.grain;
    if (code >= 95 && code <= 99) return Icons.flash_on;
    return Icons.cloud_queue;
  }

  String _formatUpdated(BuildContext context, DateTime timestamp) {
    final localizations = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final timeText = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(timestamp),
    );
    final sameDay = now.year == timestamp.year &&
        now.month == timestamp.month &&
        now.day == timestamp.day;
    if (sameDay) {
      return 'Updated $timeText';
    }
    final dateText = localizations.formatShortDate(timestamp);
    return 'Updated $dateText, $timeText';
  }

  Widget _buildMetricChip({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }

  Widget _buildCurrentConditionsCard(CitySuggestion selected) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.locationController,
        _conditionsController,
      ]),
      builder: (context, _) {
        return Card(
          key: const Key('current-conditions-card'),
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.thermostat),
                    const SizedBox(width: 8),
                    Text(
                      'Current conditions',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_conditionsController.isLoading)
                  Semantics(
                    key: const Key('current-conditions-loading'),
                    liveRegion: true,
                    label: 'Loading current conditions',
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Loading current conditions…',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  )
                else if (_conditionsController.errorMessage != null)
                  Semantics(
                    key: const Key('current-conditions-error'),
                    liveRegion: true,
                    label: _conditionsController.errorMessage,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _conditionsController.errorMessage!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          key: const Key('current-conditions-retry'),
                          onPressed: () =>
                              _conditionsController.loadForCity(selected),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                else if (_conditionsController.current != null)
                  _buildConditionsContent(
                    context,
                    _conditionsController.current!,
                    _conditionsController.lastUpdated,
                  )
                else
                  Text(
                    'Select a city to see the latest conditions.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConditionsContent(
    BuildContext context,
    CurrentConditions current,
    DateTime? lastUpdated,
  ) {
    final summary = _weatherSummary(current.weatherCode);
    return Column(
      key: const Key('current-conditions-data'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Semantics(
              label:
                  'Temperature ${current.temperature.toStringAsFixed(1)} degrees',
              child: Text(
                '${current.temperature.toStringAsFixed(1)}°',
                style: Theme.of(context)
                    .textTheme
                    .displaySmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              _weatherIcon(current.weatherCode),
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                summary,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Semantics(
              label:
                  'Wind speed ${current.windSpeed.toStringAsFixed(1)} meters per second',
              child: _buildMetricChip(
                icon: Icons.air,
                label: '${current.windSpeed.toStringAsFixed(1)} m/s',
              ),
            ),
            Semantics(
              label: 'Wind direction ${current.windDirection.toStringAsFixed(0)} degrees',
              child: _buildMetricChip(
                icon: Icons.explore,
                label: '${current.windDirection.toStringAsFixed(0)}°',
              ),
            ),
            if (current.humidity != null)
              Semantics(
                label:
                    'Humidity ${current.humidity!.toStringAsFixed(0)} percent',
                child: _buildMetricChip(
                  icon: Icons.water_drop,
                  label: '${current.humidity!.toStringAsFixed(0)}% humidity',
                ),
              ),
            if (current.isDay != null)
              Semantics(
                label: current.isDay == 1 ? 'Daytime' : 'Nighttime',
                child: _buildMetricChip(
                  icon: current.isDay == 1 ? Icons.light_mode : Icons.dark_mode,
                  label: current.isDay == 1 ? 'Day' : 'Night',
                ),
              ),
          ],
        ),
        if (lastUpdated != null) ...[
          const SizedBox(height: 12),
          Text(
            _formatUpdated(context, lastUpdated),
            key: const Key('current-conditions-updated'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool showNoResults = _shouldShowNoResults();
    final bool showLocationRow =
        widget.onUseCurrentLocation != null && _query.trim().isEmpty;
    final int listItemCount = _suggestions.length + (showLocationRow ? 1 : 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('City Search'),
      ),
      body: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FocusTraversalOrder(
                order: const NumericFocusOrder(1),
                child: TextField(
                  key: const Key('city-search-input'),
                  controller: _controller,
                  focusNode: _focusNode,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: 'Search city',
                    hintText: 'Type at least 2 letters',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.trim().isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.clear),
                            onPressed: _clearQuery,
                          ),
                  ),
                  onChanged: _onQueryChanged,
                  onSubmitted: (value) {
                    final trimmed = value.trim();
                    if (trimmed.length < 2) {
                      return;
                    }
                    _debounce?.cancel();
                    _search(trimmed);
                  },
                ),
              ),
              const SizedBox(height: 12),
              if (_isLoading)
                FocusTraversalOrder(
                  order: const NumericFocusOrder(2),
                  child: Semantics(
                    liveRegion: true,
                    label: 'Loading suggestions',
                    child: _buildLoadingState(),
                  ),
                ),
              if (_errorMessage != null)
                FocusTraversalOrder(
                  order: const NumericFocusOrder(2),
                  child: Semantics(
                    key: const Key('error-state'),
                    liveRegion: true,
                    label: _errorMessage,
                    child: _buildErrorState(),
                  ),
                ),
              if (showNoResults)
                FocusTraversalOrder(
                  order: const NumericFocusOrder(2),
                  child: Semantics(
                    key: const Key('empty-state'),
                    liveRegion: true,
                    label: 'No results',
                    child: _buildEmptyState(),
                  ),
                ),
              if (listItemCount > 0)
                FocusTraversalOrder(
                  order: const NumericFocusOrder(3),
                  child: Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Material(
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
                                    onTap: widget.onUseCurrentLocation,
                                  ),
                                );
                              }
                              final suggestionIndex = index - (showLocationRow ? 1 : 0);
                              final item = _suggestions[suggestionIndex];
                              final selectedCity = widget.locationController.selectedCity;
                              final isSelected =
                                  selectedCity != null && selectedCity.id == item.id;
                              final subtitleParts = [
                                if (item.admin1 != null && item.admin1!.isNotEmpty)
                                  item.admin1!,
                                if (item.country != null && item.country!.isNotEmpty)
                                  item.country!,
                              ];
                              final subtitle = subtitleParts.join(', ');
                              return Semantics(
                                selected: isSelected,
                                label: subtitle.isEmpty
                                    ? item.name
                                    : '${item.name}, $subtitle',
                                child: ListTile(
                                  leading: const Icon(Icons.location_on),
                                  title: _buildSuggestionTitle(
                                    context,
                                    item.name,
                                    _query,
                                  ),
                                  subtitle: subtitle.isEmpty ? null : Text(subtitle),
                                  selected: isSelected,
                                  selectedTileColor: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withOpacity(0.08),
                                  trailing: isSelected
                                      ? Icon(
                                          Icons.check_circle,
                                          color: Theme.of(context).colorScheme.primary,
                                        )
                                      : null,
                                  onTap: () => _selectSuggestion(item),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              AnimatedBuilder(
                animation: widget.locationController,
                builder: (context, _) {
                  final selected = widget.locationController.selectedCity;
                  if (selected == null) {
                    return const SizedBox.shrink();
                  }
                  return FocusTraversalOrder(
                    order: const NumericFocusOrder(4),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Semantics(
                        container: true,
                        label: [
                          selected.name,
                          if (selected.admin1 != null && selected.admin1!.isNotEmpty)
                            selected.admin1,
                          if (selected.country != null && selected.country!.isNotEmpty)
                            selected.country,
                        ].whereType<String>().join(', '),
                        child: ExcludeSemantics(
                          child: Row(
                            key: const Key('selected-city'),
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text('Selected City: ${selected.name}'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              AnimatedBuilder(
                animation: widget.locationController,
                builder: (context, _) {
                  final selected = widget.locationController.selectedCity;
                  if (selected == null) {
                    return const SizedBox.shrink();
                  }
                  return Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        children: [
                          _buildCurrentConditionsCard(selected),
                          if (_dailyForecastController != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: DailyForecastSection(
                                controller: _dailyForecastController!,
                                selectedCity: selected,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
