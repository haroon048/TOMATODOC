import 'package:flutter/foundation.dart';

import '../models/disease_risk.dart';
import '../models/lat_lon.dart';
import '../models/weather_forecast.dart';
import '../models/weather_risk_summary.dart';
import '../services/weather_location_service.dart';
import '../services/weather_risk_store.dart';
import '../services/weather_service.dart';
import '../utils/weather_risk_engine.dart';

class WeatherNotifier extends ChangeNotifier {
  final WeatherService _service;
  final WeatherLocationService _locationService;
  final WeatherRiskStore _store;

  WeatherForecast? _forecast;
  List<DiseaseRisk> _risks = [];
  bool _isLoading = false;
  bool _hasError = false;
  bool _needsLocation = false;
  LatLon? _location;
  bool _locationIsManual = false;
  WeatherRiskSummary? _lastSummary;
  DateTime? _lastUpdated;
  bool _started = false;

  WeatherNotifier({
    WeatherService? service,
    WeatherLocationService? locationService,
    WeatherRiskStore? store,
  })  : _service = service ?? WeatherService(),
        _locationService = locationService ?? WeatherLocationService(),
        _store = store ?? WeatherRiskStore();

  WeatherForecast? get forecast => _forecast;
  List<DiseaseRisk> get risks => _risks;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  bool get needsLocation => _needsLocation;
  LatLon? get location => _location;
  bool get locationIsManual => _locationIsManual;
  WeatherRiskSummary? get lastSummary => _lastSummary;
  DateTime? get lastUpdated => _lastUpdated;

  List<DiseaseRisk> get highRisks =>
      _risks.where((r) => r.level == RiskLevel.high).toList();

  Future<void> load() async {
    if (_started) return;
    _started = true;
    await _loadStoredSummary();
    if (_location == null) {
      final device = await _locationService.tryDeviceLocation();
      if (device != null) {
        _location = device;
        _locationIsManual = false;
      }
    }
    if (_location == null) {
      _needsLocation = true;
      notifyListeners();
      return;
    }
    await refresh();
  }

  Future<void> refresh() async {
    final location = _location;
    if (location == null) {
      _needsLocation = true;
      notifyListeners();
      return;
    }
    _isLoading = true;
    _hasError = false;
    _needsLocation = false;
    notifyListeners();
    try {
      final forecast = await _service.fetchWeather(
        location.latitude,
        location.longitude,
      );
      _forecast = forecast;
      _risks = WeatherRiskEngine.worstAcrossDays(forecast.days);
      _lastUpdated = DateTime.now();
      final summary = WeatherRiskSummary(
        highRiskClassIndices: highRisks.map((r) => r.classIndex).toList(),
        date: _lastUpdated!.toIso8601String().split('T').first,
        latitude: location.latitude,
        longitude: location.longitude,
      );
      _lastSummary = summary;
      await _store.saveSummary(summary);
    } catch (_) {
      _hasError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setManualLocation(LatLon location) async {
    _location = location;
    _locationIsManual = true;
    _started = true;
    await refresh();
  }

  Future<void> useDeviceLocation() async {
    final device = await _locationService.tryDeviceLocation();
    if (device == null) {
      _needsLocation = true;
      notifyListeners();
      return;
    }
    _location = device;
    _locationIsManual = false;
    _started = true;
    await refresh();
  }

  Future<void> _loadStoredSummary() async {
    try {
      _lastSummary = await _store.loadSummary();
      final summary = _lastSummary;
      if (summary != null &&
          summary.latitude != null &&
          summary.longitude != null) {
        _location = LatLon(
          latitude: summary.latitude!,
          longitude: summary.longitude!,
        );
        _locationIsManual = true;
      }
    } catch (_) {
      _lastSummary = null;
    }
  }
}
