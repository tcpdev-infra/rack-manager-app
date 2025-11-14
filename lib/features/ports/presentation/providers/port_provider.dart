import 'package:flutter/foundation.dart';
import '../../domain/entities/port.dart';
import '../../data/repositories/port_repository.dart';
import '../../../history/presentation/providers/history_provider.dart';

class PortProvider extends ChangeNotifier {
  final PortRepository _repository = PortRepository();
  HistoryProvider? _historyProvider;

  List<Port> _ports = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Port> get ports => _ports;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setHistoryProvider(HistoryProvider provider) {
    _historyProvider = provider;
  }

  // Carregar todas as portas
  Future<void> loadPorts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _ports = await _repository.getAllPorts();
    } catch (e) {
      _errorMessage = 'Erro ao carregar portas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Carregar portas de um equipamento específico
  Future<void> loadPortsByEquipment(int equipmentId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _ports = await _repository.getPortsByEquipment(equipmentId);
    } catch (e) {
      _errorMessage = 'Erro ao carregar portas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Adicionar porta
  Future<bool> addPort(Port port) async {
    try {
      final id = await _repository.createPort(port);
      await loadPorts();

      // LOG DE CRIAÇÃO
      _historyProvider?.logAction(
        entityType: 'port',
        entityId: id,
        action: 'create',
        newValue: 'Porta ${port.numeroPorta} - ${port.tipoPorta}',
      );

      return true;
    } catch (e) {
      _errorMessage = 'Erro ao adicionar porta: $e';
      notifyListeners();
      return false;
    }
  }

  // Criar múltiplas portas de uma vez
  Future<bool> createMultiplePorts(List<Port> ports) async {
    try {
      await _repository.createMultiplePorts(ports);
      await loadPorts();

      // LOG DE CRIAÇÃO MÚLTIPLA
      if (ports.isNotEmpty) {
        _historyProvider?.logAction(
          entityType: 'port',
          entityId: ports.first.equipmentId,
          action: 'create',
          newValue: '${ports.length} portas geradas automaticamente',
        );
      }

      return true;
    } catch (e) {
      _errorMessage = 'Erro ao criar portas: $e';
      notifyListeners();
      return false;
    }
  }

  // Atualizar porta
  Future<bool> updatePort(Port port) async {
    try {
      // Buscar porta antiga para comparar
      final oldPort = _ports.firstWhere((p) => p.id == port.id);

      await _repository.updatePort(port);
      await loadPorts();

      // LOGS DE ATUALIZAÇÃO - registrar cada campo alterado
      if (oldPort.status != port.status) {
        _historyProvider?.logAction(
          entityType: 'port',
          entityId: port.id!,
          action: 'update',
          fieldChanged: 'status',
          oldValue: oldPort.status,
          newValue: port.status,
        );
      }

      if (oldPort.tipoPorta != port.tipoPorta) {
        _historyProvider?.logAction(
          entityType: 'port',
          entityId: port.id!,
          action: 'update',
          fieldChanged: 'tipo_porta',
          oldValue: oldPort.tipoPorta,
          newValue: port.tipoPorta,
        );
      }

      if (oldPort.velocidade != port.velocidade) {
        _historyProvider?.logAction(
          entityType: 'port',
          entityId: port.id!,
          action: 'update',
          fieldChanged: 'velocidade',
          oldValue: oldPort.velocidade ?? 'não definida',
          newValue: port.velocidade ?? 'não definida',
        );
      }

      if (oldPort.conexaoDestino != port.conexaoDestino) {
        _historyProvider?.logAction(
          entityType: 'port',
          entityId: port.id!,
          action: 'update',
          fieldChanged: 'conexao_destino',
          oldValue: oldPort.conexaoDestino ?? 'nenhuma',
          newValue: port.conexaoDestino ?? 'nenhuma',
        );
      }

      return true;
    } catch (e) {
      _errorMessage = 'Erro ao atualizar porta: $e';
      notifyListeners();
      return false;
    }
  }

  // Deletar porta
  Future<bool> deletePort(int id) async {
    try {
      final port = _ports.firstWhere((p) => p.id == id);

      await _repository.deletePort(id);
      await loadPorts();

      // LOG DE EXCLUSÃO
      _historyProvider?.logAction(
        entityType: 'port',
        entityId: id,
        action: 'delete',
        oldValue: 'Porta ${port.numeroPorta} - ${port.tipoPorta}',
      );

      return true;
    } catch (e) {
      _errorMessage = 'Erro ao deletar porta: $e';
      notifyListeners();
      return false;
    }
  }

  // Buscar portas
  Future<void> searchPorts(String query) async {
    if (query.isEmpty) {
      await loadPorts();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _ports = await _repository.searchPorts(query);
    } catch (e) {
      _errorMessage = 'Erro na busca: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
