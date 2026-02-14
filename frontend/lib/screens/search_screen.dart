import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/current_conditions_controller.dart';
import '../controllers/daily_forecast_controller.dart';
import '../controllers/hourly_forecast_controller.dart';
import '../controllers/location_controller.dart';
import '../models/city_suggestion.dart';
import '../services/api_client.dart';
import '../ui/app_assets.dart';
import '../ui/current_conditions_card.dart';
import '../ui/daily_forecast_section.dart';
import '../ui/hourly_forecast_section.dart';
import '../ui/search_input_bar.dart';
import '../ui/suggestions_list.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.api,
    required this.currentConditionsApi,
    this.dailyForecastApi,
    this.hourlyForecastApi,
    required this.locationController,
    this.onSelected,
    this.onUseCurrentLocation,
  });

  final CitySearchApi api;
  final CurrentConditionsApi currentConditionsApi;
  /// DailyForecastApi is required if daily forecast functionality is needed.
  final DailyForecastApi? dailyForecastApi;
  final HourlyForecastApi? hourlyForecastApi;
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
  HourlyForecastController? _hourlyForecastController;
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
    if (widget.hourlyForecastApi != null) {
      _hourlyForecastController = HourlyForecastController(api: widget.hourlyForecastApi!);
    }
    // If daily forecast is required but not provided, assert for clarity.
    // assert(widget.dailyForecastApi != null, 'DailyForecastApi must be provided for daily forecast functionality.');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _conditionsController.dispose();
    _dailyForecastController?.dispose();
    _hourlyForecastController?.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _clearQuery() {
    _debounce?.cancel();
    _requestId++;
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
    _hourlyForecastController?.clear();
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
    _hourlyForecastController?.clear();

    _debounce?.cancel();

    if (trimmed.length < 2) {
      _requestId++;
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
    _hourlyForecastController?.loadForCity(suggestion);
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
                child: SearchInputBar(
                  controller: _controller,
                  focusNode: _focusNode,
                  query: _query,
                  onChanged: _onQueryChanged,
                  onSubmitted: (value) {
                    final trimmed = value.trim();
                    if (trimmed.length < 2) {
                      return;
                    }
                    _debounce?.cancel();
                    _search(trimmed);
                  },
                  onClear: _clearQuery,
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
                      child: SuggestionsList(
                        suggestions: _suggestions,
                        query: _query,
                        selectedCity: widget.locationController.selectedCity,
                        showLocationRow: showLocationRow,
                        onUseCurrentLocation: widget.onUseCurrentLocation,
                        onSelectSuggestion: _selectSuggestion,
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
                          CurrentConditionsCard(
                            controller: _conditionsController,
                            selectedCity: selected,
                          ),
                          if (_hourlyForecastController != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: HourlyForecastSection(
                                controller: _hourlyForecastController!,
                                currentConditionsController: _conditionsController,
                                selectedCity: selected,
                              ),
                            ),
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
