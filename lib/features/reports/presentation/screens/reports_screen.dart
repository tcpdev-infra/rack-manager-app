import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:csv/csv.dart';
//import 'dart:html' as html;
import '../../../racks/presentation/providers/rack_provider.dart';
import '../../../history/presentation/screens/history_screen.dart';
import '../../../alerts/presentation/screens/alerts_screen.dart';
import '../../../equipments/presentation/providers/equipment_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final rackProvider = context.read<RackProvider>();
    final equipmentProvider = context.read<EquipmentProvider>();

    await rackProvider.loadRacks();
    await equipmentProvider.loadEquipments();

    setState(() {
      _stats = _calculateStats(rackProvider, equipmentProvider);
      _isLoading = false;
    });
  }

  Map<String, dynamic> _calculateStats(
      RackProvider rackProvider, EquipmentProvider equipmentProvider) {
    final totalRacks = rackProvider.racks.length;
    final totalEquipments = equipmentProvider.equipments.length;

    final activeRacks =
        rackProvider.racks.where((r) => r.status == 'Ativo').length;

    final activeEquipments =
        equipmentProvider.equipments.where((e) => e.status == 'Ativo').length;

    int totalUs = 0;
    int occupiedUs = 0;
    for (var rack in rackProvider.racks) {
      totalUs += rack.alturaU;
      final equipmentsInRack = equipmentProvider.equipments
          .where((e) => e.rackId == rack.id)
          .toList();
      for (var equipment in equipmentsInRack) {
        occupiedUs += equipment.quantidadeU;
      }
    }

    return {
      'totalRacks': totalRacks,
      'activeRacks': activeRacks,
      'totalEquipments': totalEquipments,
      'activeEquipments': activeEquipments,
      'totalUs': totalUs,
      'occupiedUs': occupiedUs,
      'occupationPercentage': totalUs > 0 ? (occupiedUs / totalUs * 100) : 0,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Dashboard',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  _buildStatsGrid(),
                  const SizedBox(height: 32),
                  const Text(
                    'Exportar Dados',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildExportButtons(),
                  const SizedBox(height: 32),
                  const Text(
                    'Auditoria',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HistoryScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.history),
                    label: const Text('Ver Histórico de Alterações'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AlertsScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.notifications_active),
                    label: const Text('Ver Alertas do Sistema'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.35, // mais alto que largo
      children: [
        _buildStatCard('Total de Racks', _stats['totalRacks'].toString(),
            Icons.dns, Colors.blue),
        _buildStatCard('Racks Ativos', _stats['activeRacks'].toString(),
            Icons.check_circle, Colors.green),
        _buildStatCard('Total de Equipamentos',
            _stats['totalEquipments'].toString(), Icons.devices, Colors.purple),
        _buildStatCard('Equipamentos Ativos',
            _stats['activeEquipments'].toString(), Icons.power, Colors.orange),
        _buildStatCard('Total de Us', _stats['totalUs'].toString(),
            Icons.height, Colors.indigo),
        _buildStatCard(
            'Ocupação',
            '${_stats['occupationPercentage'].toStringAsFixed(1)}%',
            Icons.pie_chart,
            Colors.red),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 38, color: color),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportButtons() {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: _exportRacksCSV,
          icon: const Icon(Icons.download),
          label: const Text('Exportar Racks para CSV'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(16),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _exportEquipmentsCSV,
          icon: const Icon(Icons.download),
          label: const Text('Exportar Equipamentos para CSV'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(16),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _exportCompleteInventoryCSV,
          icon: const Icon(Icons.download),
          label: const Text('Exportar Inventário Completo'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(16),
            backgroundColor: Colors.purple,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  void _exportRacksCSV() {
    final rackProvider = context.read<RackProvider>();

    List<List<dynamic>> rows = [
      ['Código', 'Localização', 'Altura (U)', 'Status', 'Data de Cadastro'],
    ];

    for (var rack in rackProvider.racks) {
      rows.add([
        rack.codigo,
        rack.localizacao,
        rack.alturaU,
        rack.status,
        rack.createdAt ?? '',
      ]);
    }

    _downloadCSV(rows, 'racks_inventario');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Arquivo CSV de Racks baixado com sucesso!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _exportEquipmentsCSV() {
    final equipmentProvider = context.read<EquipmentProvider>();
    final rackProvider = context.read<RackProvider>();

    List<List<dynamic>> rows = [
      [
        'Tipo',
        'Fabricante',
        'Modelo',
        'Nº Série',
        'Rack',
        'Posição U',
        'Altura U',
        'Status'
      ],
    ];

    for (var equipment in equipmentProvider.equipments) {
      final rack = rackProvider.racks.firstWhere(
        (r) => r.id == equipment.rackId,
        orElse: () => rackProvider.racks.first,
      );

      rows.add([
        equipment.tipo,
        equipment.fabricante ?? '',
        equipment.modelo ?? '',
        equipment.numeroSerie ?? '',
        rack.codigo,
        equipment.posicaoU,
        equipment.quantidadeU,
        equipment.status,
      ]);
    }

    _downloadCSV(rows, 'equipamentos_inventario');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Arquivo CSV de Equipamentos baixado com sucesso!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _exportCompleteInventoryCSV() {
    final equipmentProvider = context.read<EquipmentProvider>();
    final rackProvider = context.read<RackProvider>();

    List<List<dynamic>> rows = [
      [
        'Rack',
        'Localização do Rack',
        'Altura do Rack',
        'Status do Rack',
        'Equipamento',
        'Tipo',
        'Fabricante',
        'Modelo',
        'Nº Série',
        'Posição U',
        'Altura U',
        'Status do Equipamento'
      ],
    ];

    for (var rack in rackProvider.racks) {
      final equipmentsInRack = equipmentProvider.equipments
          .where((e) => e.rackId == rack.id)
          .toList();

      if (equipmentsInRack.isEmpty) {
        rows.add([
          rack.codigo,
          rack.localizacao,
          rack.alturaU,
          rack.status,
          'SEM EQUIPAMENTOS',
          '',
          '',
          '',
          '',
          '',
          '',
          '',
        ]);
      } else {
        for (var equipment in equipmentsInRack) {
          rows.add([
            rack.codigo,
            rack.localizacao,
            rack.alturaU,
            rack.status,
            equipment.tipo,
            equipment.tipo,
            equipment.fabricante ?? '',
            equipment.modelo ?? '',
            equipment.numeroSerie ?? '',
            equipment.posicaoU,
            equipment.quantidadeU,
            equipment.status,
          ]);
        }
      }
    }

    _downloadCSV(rows, 'inventario_completo');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Inventário completo baixado com sucesso!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _downloadCSV(List<List<dynamic>> data, String filename) {
    String csvData = const ListToCsvConverter().convert(data);

    //  final bytes = html.Blob([csvData], 'text/csv;charset=utf-8;');
    //  final url = html.Url.createObjectUrlFromBlob(bytes);
    //  final anchor = html.AnchorElement(href: url)
    //    ..setAttribute('download', '$filename.csv')
    //    ..click();
    //  html.Url.revokeObjectUrl(url);
  }
}
