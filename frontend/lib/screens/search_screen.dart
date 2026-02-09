import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/location_controller.dart';
import '../models/city_suggestion.dart';
import '../services/api_client.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.api,
    required this.locationController,
    this.onSelected,
  });

  final CitySearchApi api;
  final LocationController locationController;
  final ValueChanged<CitySuggestion>? onSelected;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  int _requestId = 0;

  String _query = '';
  bool _isLoading = false;
  String? _errorMessage;
  List<CitySuggestion> _suggestions = [];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    final trimmed = value.trim();
    setState(() {
      _query = value;
      _errorMessage = null;
    });
    widget.locationController.clearSelection();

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
    });
    widget.locationController.setSelectedCity(suggestion);
    widget.onSelected?.call(suggestion);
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('City Search'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('city-search-input'),
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Search city',
                border: OutlineInputBorder(),
              ),
              onChanged: _onQueryChanged,
            ),
            const SizedBox(height: 12),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                ),
              ),
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                key: const Key('error-state'),
                style: const TextStyle(color: Colors.red),
              ),
            if (showNoResults)
              const Text(
                'No results',
                key: Key('empty-state'),
              ),
            if (_suggestions.isNotEmpty)
              Expanded(
                child: ListView.separated(
                  key: const Key('suggestion-list'),
                  itemCount: _suggestions.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = _suggestions[index];
                    final subtitleParts = [
                      if (item.admin1 != null && item.admin1!.isNotEmpty) item.admin1!,
                      if (item.country != null && item.country!.isNotEmpty) item.country!,
                    ];
                    final subtitle = subtitleParts.join(', ');
                    return ListTile(
                      title: Text(item.name),
                      subtitle: subtitle.isEmpty ? null : Text(subtitle),
                      onTap: () => _selectSuggestion(item),
                    );
                  },
                ),
              ),
            AnimatedBuilder(
              animation: widget.locationController,
              builder: (context, _) {
                final selected = widget.locationController.selectedCity;
                if (selected == null) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    'Selected: ${selected.name}',
                    key: const Key('selected-city'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
