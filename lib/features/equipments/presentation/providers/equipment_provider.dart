import 'package:flutter/foundation.dart';
import '../../domain/entities/equipment.dart';
import '../../data/repositories/equipment_repository.dart';
import '../../../history/presentation/providers/history_provider.dart';

class EquipmentProvider extends ChangeNotifier {
  final EquipmentRepository _repository = EquipmentRepository();
  HistoryProvider? _historyProvider;

  List<Equipment> _equipments = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Equipment> get equipments => _equipments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setHistoryProvider(HistoryProvider provider) {
    _historyProvider = provider;
  }

  // Carregar todos os equipamentos
  Future<void> loadEquipments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _equipments = await _repository.getAllEquipments();
    } catch (e) {
      _errorMessage = 'Erro ao carregar equipamentos: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Carregar equipamentos de um rack específico
  Future<void> loadEquipmentsByRack(int rackId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _equipments = await _repository.getEquipmentsByRack(rackId);
    } catch (e) {
      _errorMessage = 'Erro ao carregar equipamentos: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Adicionar equipamento
  Future<bool> addEquipment(Equipment equipment) async {
    try {
      final id = await _repository.createEquipment(equipment);
      await _repository.createEquipment(equipment);
      await loadEquipments();
      _historyProvider?.logAction(
        entityType: 'equipment',
        entityId: id,
        action: 'create',
        newValue: '${equipment.tipo} - ${equipment.modelo ?? ""}',
      );
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao adicionar equipamento: $e';
      notifyListeners();
      return false;
    }
  }

  // Atualizar equipamento
  Future<bool> updateEquipment(Equipment equipment) async {
    try {
      final oldEquipment = _equipments.firstWhere((e) => e.id == equipment.id);
      await _repository.updateEquipment(equipment);
      await loadEquipments();
      // ADICIONE - registrar mudanças principais
      if (oldEquipment.tipo != equipment.tipo) {
        _historyProvider?.logAction(
          entityType: 'equipment',
          entityId: equipment.id!,
          action: 'update',
          fieldChanged: 'tipo',
          oldValue: oldEquipment.tipo,
          newValue: equipment.tipo,
        );
      }
      if (oldEquipment.posicaoU != equipment.posicaoU) {
        _historyProvider?.logAction(
          entityType: 'equipment',
          entityId: equipment.id!,
          action: 'update',
          fieldChanged: 'posicao_u',
          oldValue: oldEquipment.posicaoU.toString(),
          newValue: equipment.posicaoU.toString(),
        );
      }
      if (oldEquipment.status != equipment.status) {
        _historyProvider?.logAction(
          entityType: 'equipment',
          entityId: equipment.id!,
          action: 'update',
          fieldChanged: 'status',
          oldValue: oldEquipment.status,
          newValue: equipment.status,
        );
      }
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao atualizar equipamento: $e';
      notifyListeners();
      return false;
    }
  }

  // Deletar equipamento
  Future<bool> deleteEquipment(int id) async {
    try {
      final equipment = _equipments.firstWhere((e) => e.id == id);
      await _repository.deleteEquipment(id);
      await loadEquipments();
      _historyProvider?.logAction(
        entityType: 'equipment',
        entityId: id,
        action: 'delete',
        oldValue: '${equipment.tipo} - ${equipment.modelo ?? ""}',
      );
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao deletar equipamento: $e';
      notifyListeners();
      return false;
    }
  }

  // Buscar equipamentos
  Future<void> searchEquipments(String query) async {
    if (query.isEmpty) {
      await loadEquipments();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _equipments = await _repository.searchEquipments(query);
    } catch (e) {
      _errorMessage = 'Erro na busca: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
