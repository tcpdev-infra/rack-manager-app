import '../../domain/entities/alert.dart';
import '../../../racks/data/repositories/rack_repository.dart';
import '../../../equipments/data/repositories/equipment_repository.dart';
import '../../../ports/data/repositories/port_repository.dart';

class AlertService {
  final RackRepository _rackRepository = RackRepository();
  final EquipmentRepository _equipmentRepository = EquipmentRepository();
  final PortRepository _portRepository = PortRepository();

  Future<List<Alert>> checkAllAlerts() async {
    List<Alert> alerts = [];

    // Verificar alertas de racks
    alerts.addAll(await _checkRackAlerts());

    // Verificar alertas de equipamentos
    alerts.addAll(await _checkEquipmentAlerts());

    // Verificar alertas de portas
    alerts.addAll(await _checkPortAlerts());

    return alerts;
  }

  Future<List<Alert>> _checkRackAlerts() async {
    List<Alert> alerts = [];
    final racks = await _rackRepository.getAllRacks();

    for (var rack in racks) {
      // Pegar equipamentos do rack
      final equipments =
          await _equipmentRepository.getEquipmentsByRack(rack.id!);

      // Calcular ocupação
      int totalUs = rack.alturaU;
      int occupiedUs = equipments.fold(0, (sum, e) => sum + e.quantidadeU);
      double occupationPercentage = (occupiedUs / totalUs) * 100;

      // Alerta: Rack quase cheio (>80%)
      if (occupationPercentage > 80 && occupationPercentage < 100) {
        alerts.add(Alert(
          id: 'rack_${rack.id}_occupation',
          type: 'warning',
          title: 'Rack Quase Cheio',
          message:
              'O rack ${rack.codigo} está ${occupationPercentage.toStringAsFixed(1)}% ocupado. Considere planejar expansão.',
          entityType: 'rack',
          entityId: rack.id,
          severity: 'medium',
          timestamp: DateTime.now(),
        ));
      }

      // Alerta: Rack completamente cheio
      if (occupationPercentage >= 100) {
        alerts.add(Alert(
          id: 'rack_${rack.id}_full',
          type: 'error',
          title: 'Rack Cheio',
          message:
              'O rack ${rack.codigo} está completamente cheio (${occupationPercentage.toStringAsFixed(1)}%). Não há espaço disponível.',
          entityType: 'rack',
          entityId: rack.id,
          severity: 'high',
          timestamp: DateTime.now(),
        ));
      }

      // Alerta: Rack vazio
      if (occupiedUs == 0) {
        alerts.add(Alert(
          id: 'rack_${rack.id}_empty',
          type: 'info',
          title: 'Rack Vazio',
          message: 'O rack ${rack.codigo} não possui equipamentos instalados.',
          entityType: 'rack',
          entityId: rack.id,
          severity: 'low',
          timestamp: DateTime.now(),
        ));
      }

      // Alerta: Rack em manutenção
      if (rack.status.toLowerCase() == 'manutenção') {
        alerts.add(Alert(
          id: 'rack_${rack.id}_maintenance',
          type: 'warning',
          title: 'Rack em Manutenção',
          message: 'O rack ${rack.codigo} está marcado como em manutenção.',
          entityType: 'rack',
          entityId: rack.id,
          severity: 'medium',
          timestamp: DateTime.now(),
        ));
      }
    }

    return alerts;
  }

  Future<List<Alert>> _checkEquipmentAlerts() async {
    List<Alert> alerts = [];
    final equipments = await _equipmentRepository.getAllEquipments();

    for (var equipment in equipments) {
      // Alerta: Equipamento inativo
      if (equipment.status.toLowerCase() == 'inativo') {
        alerts.add(Alert(
          id: 'equipment_${equipment.id}_inactive',
          type: 'warning',
          title: 'Equipamento Inativo',
          message:
              '${equipment.tipo} ${equipment.modelo ?? ""} está marcado como inativo.',
          entityType: 'equipment',
          entityId: equipment.id,
          severity: 'medium',
          timestamp: DateTime.now(),
        ));
      }

      // Alerta: Equipamento em manutenção
      if (equipment.status.toLowerCase() == 'manutenção') {
        alerts.add(Alert(
          id: 'equipment_${equipment.id}_maintenance',
          type: 'warning',
          title: 'Equipamento em Manutenção',
          message:
              '${equipment.tipo} ${equipment.modelo ?? ""} está em manutenção.',
          entityType: 'equipment',
          entityId: equipment.id,
          severity: 'medium',
          timestamp: DateTime.now(),
        ));
      }

      // Alerta: Equipamento sem foto
      if (equipment.fotoBase64 == null) {
        alerts.add(Alert(
          id: 'equipment_${equipment.id}_no_photo',
          type: 'info',
          title: 'Sem Foto',
          message:
              '${equipment.tipo} ${equipment.modelo ?? ""} não possui foto cadastrada.',
          entityType: 'equipment',
          entityId: equipment.id,
          severity: 'low',
          timestamp: DateTime.now(),
        ));
      }
    }

    return alerts;
  }

  Future<List<Alert>> _checkPortAlerts() async {
    List<Alert> alerts = [];
    final ports = await _portRepository.getAllPorts();

    // Agrupar portas por equipamento
    Map<int, List<dynamic>> portsByEquipment = {};
    for (var port in ports) {
      if (!portsByEquipment.containsKey(port.equipmentId)) {
        portsByEquipment[port.equipmentId] = [];
      }
      portsByEquipment[port.equipmentId]!.add(port);
    }

    // Verificar cada equipamento
    for (var entry in portsByEquipment.entries) {
      int equipmentId = entry.key;
      List<dynamic> equipmentPorts = entry.value;

      final totalPorts = equipmentPorts.length;
      final connectedPorts =
          equipmentPorts.where((p) => p.status == 'Conectado').length;
      final disabledPorts =
          equipmentPorts.where((p) => p.status == 'Desabilitado').length;

      double usagePercentage = (connectedPorts / totalPorts) * 100;

      // Alerta: Todas portas conectadas
      if (connectedPorts == totalPorts) {
        alerts.add(Alert(
          id: 'equipment_${equipmentId}_ports_full',
          type: 'warning',
          title: 'Todas as Portas Conectadas',
          message:
              'Equipamento #$equipmentId está com todas as $totalPorts portas conectadas.',
          entityType: 'port',
          entityId: equipmentId,
          severity: 'medium',
          timestamp: DateTime.now(),
        ));
      }

      // Alerta: Muitas portas desabilitadas
      if (disabledPorts > totalPorts * 0.3) {
        alerts.add(Alert(
          id: 'equipment_${equipmentId}_ports_disabled',
          type: 'info',
          title: 'Muitas Portas Desabilitadas',
          message:
              'Equipamento #$equipmentId tem $disabledPorts portas desabilitadas de $totalPorts.',
          entityType: 'port',
          entityId: equipmentId,
          severity: 'low',
          timestamp: DateTime.now(),
        ));
      }

      // Alerta: Alto uso de portas (>80%)
      if (usagePercentage > 80 && usagePercentage < 100) {
        alerts.add(Alert(
          id: 'equipment_${equipmentId}_ports_high_usage',
          type: 'warning',
          title: 'Alto Uso de Portas',
          message:
              'Equipamento #$equipmentId está com ${usagePercentage.toStringAsFixed(1)}% das portas conectadas.',
          entityType: 'port',
          entityId: equipmentId,
          severity: 'medium',
          timestamp: DateTime.now(),
        ));
      }
    }

    return alerts;
  }
}
