import 'package:flutter/foundation.dart';
import '../../domain/entities/rack.dart';
import '../../data/repositories/rack_repository.dart';
import '../../../history/presentation/providers/history_provider.dart';

class RackProvider extends ChangeNotifier {
  final RackRepository _repository = RackRepository();
  HistoryProvider? _historyProvider;

  List<Rack> _racks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Rack> get racks => _racks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setHistoryProvider(HistoryProvider provider) {
    _historyProvider = provider;
  }

  // Carregar todos os racks
  Future<void> loadRacks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _racks = await _repository.getAllRacks();
    } catch (e) {
      _errorMessage = 'Erro ao carregar racks: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Adicionar rack
  Future<bool> addRack(Rack rack) async {
    try {
      final id = await _repository.createRack(rack);
      await _repository.createRack(rack);
      await loadRacks();
      _historyProvider?.logAction(
        entityType: 'rack',
        entityId: id,
        action: 'create',
        newValue: rack.codigo,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao adicionar rack: $e';
      notifyListeners();
      return false;
    }
  }

  // Atualizar rack
  Future<bool> updateRack(Rack rack) async {
    try {
      // Buscar rack antigo para comparar
      final oldRack = _racks.firstWhere((r) => r.id == rack.id);
      await _repository.updateRack(rack);
      await loadRacks();
      // ADICIONE ESTES LOGS - registrar cada campo alterado
      if (oldRack.codigo != rack.codigo) {
        _historyProvider?.logAction(
          entityType: 'rack',
          entityId: rack.id!,
          action: 'update',
          fieldChanged: 'codigo',
          oldValue: oldRack.codigo,
          newValue: rack.codigo,
        );
      }
      if (oldRack.localizacao != rack.localizacao) {
        _historyProvider?.logAction(
          entityType: 'rack',
          entityId: rack.id!,
          action: 'update',
          fieldChanged: 'localizacao',
          oldValue: oldRack.localizacao,
          newValue: rack.localizacao,
        );
      }
      if (oldRack.alturaU != rack.alturaU) {
        _historyProvider?.logAction(
          entityType: 'rack',
          entityId: rack.id!,
          action: 'update',
          fieldChanged: 'altura_u',
          oldValue: oldRack.alturaU.toString(),
          newValue: rack.alturaU.toString(),
        );
      }
      if (oldRack.status != rack.status) {
        _historyProvider?.logAction(
          entityType: 'rack',
          entityId: rack.id!,
          action: 'update',
          fieldChanged: 'status',
          oldValue: oldRack.status,
          newValue: rack.status,
        );
      }
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao atualizar rack: $e';
      notifyListeners();
      return false;
    }
  }

  // Deletar rack
  Future<bool> deleteRack(int id) async {
    try {
      final rack = _racks.firstWhere((r) => r.id == id);
      await _repository.deleteRack(id);
      await loadRacks();
      _historyProvider?.logAction(
        entityType: 'rack',
        entityId: id,
        action: 'delete',
        oldValue: rack.codigo,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao deletar rack: $e';
      notifyListeners();
      return false;
    }
  }

  // Buscar racks
  Future<void> searchRacks(String query) async {
    if (query.isEmpty) {
      await loadRacks();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _racks = await _repository.searchRacks(query);
    } catch (e) {
      _errorMessage = 'Erro na busca: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
