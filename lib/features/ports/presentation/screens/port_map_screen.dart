import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../equipments/domain/entities/equipment.dart';
import '../../domain/entities/port.dart';
import '../providers/port_provider.dart';
import 'port_form_screen.dart';

class PortMapScreen extends StatefulWidget {
  final Equipment equipment;

  const PortMapScreen({Key? key, required this.equipment}) : super(key: key);

  @override
  State<PortMapScreen> createState() => _PortMapScreenState();
}

class _PortMapScreenState extends State<PortMapScreen> {
  bool _isLoading = true;
  List<Port> _ports = [];

  @override
  void initState() {
    super.initState();
    _loadPorts();
  }

  Future<void> _loadPorts() async {
    final provider = context.read<PortProvider>();
    await provider.loadPortsByEquipment(widget.equipment.id!);
    setState(() {
      _ports = provider.ports;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Portas - ${widget.equipment.tipo}'),
            if (widget.equipment.modelo != null)
              Text(
                widget.equipment.modelo!,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.normal),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPorts,
          ),
          if (_ports.isEmpty)
            IconButton(
              icon: const Icon(Icons.auto_fix_high),
              tooltip: 'Gerar Portas Automaticamente',
              onPressed: _showGeneratePortsDialog,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _ports.isEmpty
              ? _buildEmptyState()
              : Column(
                  children: [
                    _buildSummary(),
                    Expanded(child: _buildPortGrid()),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToPortForm(null),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cable, size: 100, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'Nenhuma porta cadastrada',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showGeneratePortsDialog,
            icon: const Icon(Icons.auto_fix_high),
            label: const Text('Gerar Portas Automaticamente'),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final total = _ports.length;
    final conectadas = _ports.where((p) => p.status == 'Conectado').length;
    final livres = _ports.where((p) => p.status == 'Livre').length;
    final percentual =
        total > 0 ? (conectadas / total * 100).toStringAsFixed(1) : '0';

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem('Total', total.toString(), Colors.blue),
                _buildSummaryItem(
                    'Conectadas', conectadas.toString(), Colors.green),
                _buildSummaryItem('Livres', livres.toString(), Colors.orange),
                _buildSummaryItem('Uso', '$percentual%', Colors.purple),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: total > 0 ? conectadas / total : 0,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
              minHeight: 8,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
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
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildPortGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 1,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _ports.length,
      itemBuilder: (context, index) {
        final port = _ports[index];
        return _buildPortCard(port);
      },
    );
  }

  Widget _buildPortCard(Port port) {
    final isConnected = port.status == 'Conectado';
    final color = _getColorByStatus(port.status);

    return GestureDetector(
      onTap: () => _navigateToPortForm(port),
      onLongPress: () => _showPortDetails(port),
      child: Card(
        color: color.withOpacity(0.1),
        elevation: 2,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isConnected ? Icons.cable : Icons.power_off,
                color: color,
                size: 32,
              ),
              const SizedBox(height: 4),
              Text(
                'P${port.numeroPorta}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: color,
                ),
              ),
              if (port.velocidade != null)
                Text(
                  port.velocidade!,
                  style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getColorByStatus(String status) {
    switch (status.toLowerCase()) {
      case 'conectado':
        return Colors.green;
      case 'livre':
        return Colors.orange;
      case 'desabilitado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showGeneratePortsDialog() {
    final controller = TextEditingController(text: '24');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gerar Portas Automaticamente'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Quantas portas este equipamento possui?'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Número de Portas',
                hintText: 'Ex: 24, 48',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final numPorts = int.tryParse(controller.text);
              if (numPorts != null && numPorts > 0) {
                Navigator.pop(context);
                _generatePorts(numPorts);
              }
            },
            child: const Text('Gerar'),
          ),
        ],
      ),
    );
  }

  Future<void> _generatePorts(int numPorts) async {
    final ports = List.generate(
      numPorts,
      (index) => Port(
        equipmentId: widget.equipment.id!,
        numeroPorta: index + 1,
        tipoPorta: 'RJ45',
        status: 'Livre',
        velocidade: '1Gbps',
      ),
    );

    final provider = context.read<PortProvider>();
    final success = await provider.createMultiplePorts(ports);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$numPorts portas geradas com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
      _loadPorts();
    }
  }

  void _navigateToPortForm(Port? port) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PortFormScreen(
          equipment: widget.equipment,
          port: port,
        ),
      ),
    ).then((_) => _loadPorts());
  }

  void _showPortDetails(Port port) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Porta ${port.numeroPorta}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Tipo', port.tipoPorta),
            _buildDetailRow('Status', port.status),
            if (port.velocidade != null)
              _buildDetailRow('Velocidade', port.velocidade!),
            if (port.conexaoDestino != null)
              _buildDetailRow('Conectado em', port.conexaoDestino!),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToPortForm(port);
            },
            child: const Text('Editar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
