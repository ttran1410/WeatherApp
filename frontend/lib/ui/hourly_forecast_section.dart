import 'package:flutter/material.dart';

import '../controllers/current_conditions_controller.dart';
import '../controllers/hourly_forecast_controller.dart';
import '../models/city_suggestion.dart';
import '../models/current_conditions.dart';
import '../models/hourly_forecast.dart';
import 'hourly_forecast_header.dart';
import 'hourly_forecast_hour_card.dart';
import 'hourly_forecast_states.dart';
import 'weather_presenter.dart';

class HourlyForecastSection extends StatefulWidget {
  const HourlyForecastSection({
    super.key,
    required this.controller,
    this.currentConditionsController,
    required this.selectedCity,
  });

  final HourlyForecastController controller;
  final CurrentConditionsController? currentConditionsController;
  final CitySuggestion? selectedCity;

  static const double sectionRadius = 16;

  @override
  State<HourlyForecastSection> createState() => _HourlyForecastSectionState();
}

class _HourlyForecastSectionState extends State<HourlyForecastSection> {
  static const double _desktopBreakpoint = 1024;
  static const double _itemSpacing = 10;
  static const int _scrollCardStep = 3;

  final ScrollController _scrollController = ScrollController();
  late Listenable _mergedListenable;
  bool _canScrollBackward = false;
  bool _canScrollForward = false;
  bool _isTimelineHovered = false;

  @override
  void initState() {
    super.initState();
    _mergedListenable = _buildMergedListenable();
    _scrollController.addListener(_updateScrollButtons);
  }

  @override
  void didUpdateWidget(covariant HourlyForecastSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        oldWidget.currentConditionsController !=
            widget.currentConditionsController) {
      _mergedListenable = _buildMergedListenable();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateScrollButtons);
    _scrollController.dispose();
    super.dispose();
  }

  Listenable _buildMergedListenable() {
    return Listenable.merge(
      [
        widget.controller,
        if (widget.currentConditionsController != null)
          widget.currentConditionsController!,
      ],
    );
  }

  void _scheduleScrollButtonsUpdate() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _updateScrollButtons();
    });
  }

  void _updateScrollButtons() {
    if (!_scrollController.hasClients) {
      if (_canScrollBackward || _canScrollForward) {
        setState(() {
          _canScrollBackward = false;
          _canScrollForward = false;
        });
      }
      return;
    }

    final position = _scrollController.position;
    final canBack = position.pixels > 0.5;
    final canForward = position.maxScrollExtent - position.pixels > 0.5;
    if (_canScrollBackward == canBack && _canScrollForward == canForward) {
      return;
    }
    setState(() {
      _canScrollBackward = canBack;
      _canScrollForward = canForward;
    });
  }

  Future<void> _scrollByCards({required bool forward}) async {
    if (!_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;
    final double scrollDelta =
        _scrollCardStep * (HourlyForecastHourCard.cardWidth + _itemSpacing);
    final double target = forward
        ? (position.pixels + scrollDelta)
        : (position.pixels - scrollDelta);
    final clampedTarget =
        target.clamp(position.minScrollExtent, position.maxScrollExtent).toDouble();
    await _scrollController.animateTo(
      clampedTarget,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= _desktopBreakpoint;
    final bool showDesktopArrows = isDesktop && _isTimelineHovered;

    return AnimatedBuilder(
      animation: _mergedListenable,
      builder: (context, _) {
        if (widget.controller.isLoading) {
          return const HourlyForecastLoadingState();
        }
        if (widget.controller.errorMessage != null) {
          return HourlyForecastErrorState(
            error: widget.controller.errorMessage!,
            onRetry: widget.selectedCity == null
                ? null
                : () => widget.controller.loadForCity(widget.selectedCity!),
          );
        }

        final points = _buildTimelinePoints(
          forecastPoints:
              widget.controller.forecast?.hourly ?? const <HourlyForecastPoint>[],
          current: widget.currentConditionsController?.current,
        );
        if (points.isEmpty) {
          return HourlyForecastEmptyState(
            onRefresh: widget.selectedCity == null
                ? null
                : () => widget.controller.loadForCity(widget.selectedCity!),
          );
        }

        _scheduleScrollButtonsUpdate();
        final hasCurrentNow = widget.currentConditionsController?.current != null;

        return Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(HourlyForecastSection.sectionRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              key: const Key('hourly-forecast-data'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HourlyForecastHeader(
                  lastUpdated: widget.controller.lastUpdated,
                  refreshEnabled: widget.selectedCity != null,
                  onRefresh: widget.selectedCity == null
                      ? null
                      : () => widget.controller.loadForCity(widget.selectedCity!),
                ),
                const SizedBox(height: 8),
                MouseRegion(
                  onEnter: (_) {
                    if (!isDesktop || _isTimelineHovered) {
                      return;
                    }
                    setState(() {
                      _isTimelineHovered = true;
                    });
                  },
                  onHover: (_) {
                    if (!isDesktop || _isTimelineHovered) {
                      return;
                    }
                    setState(() {
                      _isTimelineHovered = true;
                    });
                  },
                  onExit: (_) {
                    if (!isDesktop || !_isTimelineHovered) {
                      return;
                    }
                    setState(() {
                      _isTimelineHovered = false;
                    });
                  },
                  child: Row(
                    key: const Key('hourly-forecast-timeline'),
                    children: [
                      if (showDesktopArrows)
                        IconButton(
                          key: const Key('hourly-forecast-prev'),
                          onPressed: _canScrollBackward
                              ? () => _scrollByCards(forward: false)
                              : null,
                          icon: const Icon(Icons.chevron_left),
                          tooltip: 'Previous hours',
                        ),
                      Expanded(
                        child: SizedBox(
                          height: HourlyForecastHourCard.cardHeight,
                          child: ListView.separated(
                            key: const Key('hourly-forecast-list'),
                            controller: _scrollController,
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics(),
                            ),
                            itemCount: points.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              final point = points[index];
                              final isNow = hasCurrentNow && index == 0;
                              final hourLabel = isNow
                                  ? 'Now'
                                  : WeatherPresenter.displayHourLabel(context, point.time);
                              return HourlyForecastHourCard(
                                point: point,
                                index: index,
                                hourLabel: hourLabel,
                                isNow: isNow,
                              );
                            },
                          ),
                        ),
                      ),
                      if (showDesktopArrows)
                        IconButton(
                          key: const Key('hourly-forecast-next'),
                          onPressed: _canScrollForward
                              ? () => _scrollByCards(forward: true)
                              : null,
                          icon: const Icon(Icons.chevron_right),
                          tooltip: 'Next hours',
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<HourlyForecastPoint> _buildTimelinePoints({
    required List<HourlyForecastPoint> forecastPoints,
    required CurrentConditions? current,
  }) {
    if (current == null) {
      return forecastPoints;
    }

    final nowPoint = HourlyForecastPoint(
      time: current.time,
      temperature: current.temperature,
      weatherCode: current.weatherCode,
      precipitationProbability: 0,
      windSpeed: current.windSpeed,
      isDay: current.isDay ?? 1,
    );

    if (forecastPoints.isEmpty) {
      return [nowPoint];
    }

    final remainingPoints = _isSameHour(forecastPoints.first.time, current.time)
        ? forecastPoints.skip(1)
        : forecastPoints;
    return [nowPoint, ...remainingPoints];
  }

  bool _isSameHour(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day &&
        first.hour == second.hour;
  }
}
