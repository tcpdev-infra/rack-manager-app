import 'package:flutter/foundation.dart';
import '../../domain/entities/history_entry.dart';
import '../../data/repositories/history_repository.dart';

class HistoryProvider extends ChangeNotifier {
  final HistoryRepository _repository = HistoryRepository();

  List<HistoryEntry> _entries = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<HistoryEntry> get entries => _entries;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Carregar todos os registros
  Future<void> loadEntries({int? limit}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _entries = await _repository.getAllEntries(limit: limit);
    } catch (e) {
      _errorMessage = 'Erro ao carregar histórico: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Carregar por entidade
  Future<void> loadByEntity(String entityType, int entityId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _entries = await _repository.getEntriesByEntity(entityType, entityId);
    } catch (e) {
      _errorMessage = 'Erro ao carregar histórico: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Registrar nova entrada
  Future<void> logAction({
    required String entityType,
    required int entityId,
    required String action,
    String? fieldChanged,
    String? oldValue,
    String? newValue,
  }) async {
    try {
      final entry = HistoryEntry(
        entityType: entityType,
        entityId: entityId,
        action: action,
        fieldChanged: fieldChanged,
        oldValue: oldValue,
        newValue: newValue,
        userName: 'Sistema', // Pode ser substituído por usuário real
        timestamp: DateTime.now().toIso8601String(),
      );

      await _repository.createEntry(entry);
    } catch (e) {
      _errorMessage = 'Erro ao registrar ação: $e';
      notifyListeners();
    }
  }

  // Limpar histórico antigo
  Future<void> clearOldEntries(int days) async {
    try {
      final before = DateTime.now().subtract(Duration(days: days));
      await _repository.deleteOldEntries(before);
      await loadEntries();
    } catch (e) {
      _errorMessage = 'Erro ao limpar histórico: $e';
      notifyListeners();
    }
  }

  // Obter contagem total
  Future<int> getTotalCount() async {
    return await _repository.getTotalCount();
  }
}
