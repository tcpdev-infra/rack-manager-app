import 'package:flutter/foundation.dart';
import '../../domain/entities/alert.dart';
import '../../data/services/alert_service.dart';

class AlertProvider extends ChangeNotifier {
  final AlertService _service = AlertService();
  List<Alert> _alerts = [];
  bool _isLoading = false;

  List<Alert> get alerts => _alerts;
  bool get isLoading => _isLoading;
  List<Alert> get criticalAlerts =>
      _alerts.where((a) => a.severity == 'critical').toList();
  List<Alert> get highAlerts =>
      _alerts.where((a) => a.severity == 'high').toList();
  List<Alert> get mediumAlerts =>
      _alerts.where((a) => a.severity == 'medium').toList();
  List<Alert> get lowAlerts =>
      _alerts.where((a) => a.severity == 'low').toList();

  Future<void> loadAlerts() async {
    _isLoading = true;
    notifyListeners();
    _alerts = await _service.checkAllAlerts();
    _isLoading = false;
    notifyListeners();
  }

  void markAsRead(String alertId) {
    final index = _alerts.indexWhere((a) => a.id == alertId);
    if (index != -1) {
      _alerts[index] = _alerts[index].copyWith(isRead: true);
      notifyListeners();
    }
  }
}
