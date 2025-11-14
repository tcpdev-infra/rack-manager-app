import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/rack.dart';
import '../../../equipments/domain/entities/equipment.dart';
import '../../../equipments/presentation/providers/equipment_provider.dart';
import '../../../scanner/presentation/screens/qr_generator_screen.dart';

class RackDetailScreen extends StatefulWidget {
  final Rack rack;

  const RackDetailScreen({Key? key, required this.rack}) : super(key: key);

  @override
  State<RackDetailScreen> createState() => _RackDetailScreenState();
}

class _RackDetailScreenState extends State<RackDetailScreen> {
  List<Equipment> _equipments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEquipments();
  }

  Future<void> _loadEquipments() async {
    final provider = context.read<EquipmentProvider>();
    await provider.loadEquipmentsByRack(widget.rack.id!);
    setState(() {
      _equipments = provider.equipments;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.rack.codigo),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code),
            tooltip: 'Gerar QR Code',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => QRGeneratorScreen(rack: widget.rack),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEquipments,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Informações do Rack
                  _buildRackInfo(),
                  const Divider(height: 32),
                  // Visualização Gráfica
                  _buildRackVisualization(),
                  const SizedBox(height: 20),
                  // Lista de Equipamentos
                  _buildEquipmentList(),
                ],
              ),
            ),
    );
  }

  Widget _buildRackInfo() {
    final ocupados = _calculateOccupiedUs();
    final livres = widget.rack.alturaU - ocupados;
    final percentual =
        (ocupados / widget.rack.alturaU * 100).toStringAsFixed(1);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.rack.localizacao,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoColumn(
                    'Altura Total', '${widget.rack.alturaU}U', Colors.blue),
                _buildInfoColumn('Ocupados', '${ocupados}U', Colors.orange),
                _buildInfoColumn('Livres', '${livres}U', Colors.green),
                _buildInfoColumn('Ocupação', '$percentual%', Colors.purple),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: ocupados / widget.rack.alturaU,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                ocupados / widget.rack.alturaU > 0.8 ? Colors.red : Colors.blue,
              ),
              minHeight: 10,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  int _calculateOccupiedUs() {
    int total = 0;
    for (var equipment in _equipments) {
      total += equipment.quantidadeU;
    }
    return total;
  }

  Widget _buildRackVisualization() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: List.generate(
          widget.rack.alturaU,
          (index) => _buildRackUnit(widget.rack.alturaU - index),
        ),
      ),
    );
  }

  Widget _buildRackUnit(int unitNumber) {
    final equipment = _getEquipmentAtPosition(unitNumber);
    final isOccupied = equipment != null;
    final isFirstUnit = equipment != null && equipment.posicaoU == unitNumber;

    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: isOccupied ? _getColorByType(equipment.tipo) : Colors.grey[100],
        border: Border(
          bottom: BorderSide(color: Colors.grey[400]!, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Número da unidade
          Container(
            width: 50,
            color: Colors.grey[800],
            child: Center(
              child: Text(
                unitNumber.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          // Área do equipamento
          Expanded(
            child: isOccupied && isFirstUnit
                ? Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Icon(
                          _getIconByType(equipment.tipo),
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${equipment.tipo} - ${equipment.modelo ?? ""}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${equipment.quantidadeU}U',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                : isOccupied
                    ? const SizedBox()
                    : Center(
                        child: Text(
                          'Livre',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Equipment? _getEquipmentAtPosition(int unitNumber) {
    for (var equipment in _equipments) {
      final startPos = equipment.posicaoU;
      final endPos = startPos + equipment.quantidadeU - 1;
      if (unitNumber >= startPos && unitNumber <= endPos) {
        return equipment;
      }
    }
    return null;
  }

  Color _getColorByType(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'servidor':
        return Colors.blue[700]!;
      case 'switch':
        return Colors.green[700]!;
      case 'patch panel':
        return Colors.orange[700]!;
      case 'roteador':
        return Colors.purple[700]!;
      case 'firewall':
        return Colors.red[700]!;
      default:
        return Colors.grey[700]!;
    }
  }

  IconData _getIconByType(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'servidor':
        return Icons.storage;
      case 'switch':
        return Icons.hub;
      case 'patch panel':
        return Icons.cable;
      case 'roteador':
        return Icons.router;
      case 'firewall':
        return Icons.security;
      default:
        return Icons.device_unknown;
    }
  }

  Widget _buildEquipmentList() {
    if (_equipments.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'Nenhum equipamento neste rack',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Equipamentos (${_equipments.length})',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _equipments.length,
          itemBuilder: (context, index) {
            final equipment = _equipments[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: _getColorByType(equipment.tipo),
                child: Icon(
                  _getIconByType(equipment.tipo),
                  color: Colors.white,
                ),
              ),
              title: Text(equipment.tipo),
              subtitle: Text(
                'Posição: ${equipment.posicaoU}U a ${equipment.posicaoU + equipment.quantidadeU - 1}U',
              ),
              trailing: Text(
                '${equipment.quantidadeU}U',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
