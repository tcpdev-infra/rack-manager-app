import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/equipment.dart';
import '../providers/equipment_provider.dart';
import '../../../racks/presentation/providers/rack_provider.dart';
import '../../../ports/presentation/providers/port_provider.dart';
import '../../../ports/presentation/screens/port_map_screen.dart';
import '../../../scanner/presentation/screens/qr_generator_screen.dart';
import '../../../scanner/presentation/screens/qr_scanner_screen.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'equipment_form_screen.dart';

class EquipmentListScreen extends StatefulWidget {
  const EquipmentListScreen({Key? key}) : super(key: key);

  @override
  State<EquipmentListScreen> createState() => _EquipmentListScreenState();
}

class _EquipmentListScreenState extends State<EquipmentListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EquipmentProvider>().loadEquipments();
      context.read<RackProvider>().loadRacks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipamentos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Escanear QR Code',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const QRScannerScreen(),
                ),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por tipo, modelo ou serial',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                context.read<EquipmentProvider>().searchEquipments(value);
              },
            ),
          ),
        ),
      ),
      body: Consumer<EquipmentProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 60, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(provider.errorMessage!),
                  ElevatedButton(
                    onPressed: () => provider.loadEquipments(),
                    child: const Text('Tentar Novamente'),
                  ),
                ],
              ),
            );
          }

          if (provider.equipments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.devices, size: 100, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Nenhum equipamento cadastrado',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: provider.equipments.length,
            padding: const EdgeInsets.all(8),
            itemBuilder: (context, index) {
              final equipment = provider.equipments[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar/ícone à esquerda
                      equipment.fotoBase64 != null
                          ? CircleAvatar(
                              radius: 25,
                              backgroundImage: MemoryImage(
                                  base64Decode(equipment.fotoBase64!)),
                            )
                          : CircleAvatar(
                              backgroundColor: _getColorByType(equipment.tipo),
                              child: Icon(
                                _getIconByType(equipment.tipo),
                                color: Colors.white,
                              ),
                            ),

                      const SizedBox(width: 12),

                      // Coluna com texto, ocupa tudo disponível
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              equipment.tipo,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (equipment.modelo != null)
                              Text('Modelo: ${equipment.modelo}',
                                  overflow: TextOverflow.ellipsis),
                            Text(
                              'Posição: ${equipment.posicaoU}U (${equipment.quantidadeU}U)',
                              overflow: TextOverflow.ellipsis,
                            ),
                            FutureBuilder(
                              future: _getRackName(context, equipment.rackId),
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  return Text(
                                    'Rack: ${snapshot.data}',
                                    style: TextStyle(
                                      color: Colors.blue[700],
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  );
                                }
                                return const SizedBox();
                              },
                            ),
                            FutureBuilder<int>(
                              future: _getPortCount(context, equipment.id!),
                              builder: (context, snapshot) {
                                if (snapshot.hasData && snapshot.data! > 0) {
                                  return Row(
                                    children: [
                                      Icon(Icons.cable,
                                          size: 14, color: Colors.purple[700]),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${snapshot.data} portas',
                                        style: TextStyle(
                                          color: Colors.purple[700],
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  );
                                }
                                return const SizedBox();
                              },
                            ),
                          ],
                        ),
                      ),

                      // Ícones de ação à direita
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.qr_code, color: Colors.teal),
                            tooltip: 'Gerar QR Code',
                            onPressed: () => _showQRCode(context, equipment),
                          ),
                          IconButton(
                            icon: const Icon(Icons.cable, color: Colors.purple),
                            tooltip: 'Ver Portas',
                            onPressed: () =>
                                _navigateToPortMap(context, equipment),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () =>
                                _navigateToForm(context, equipment),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () =>
                                _confirmDelete(context, equipment.id!),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToForm(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Novo Equipamento'),
      ),
    );
  }

  Color _getColorByType(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'servidor':
        return Colors.blue;
      case 'switch':
        return Colors.green;
      case 'patch panel':
        return Colors.orange;
      case 'roteador':
        return Colors.purple;
      case 'firewall':
        return Colors.red;
      default:
        return Colors.grey;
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

  Future<String> _getRackName(BuildContext context, int rackId) async {
    final rackProvider = context.read<RackProvider>();
    final rack = rackProvider.racks.firstWhere(
      (r) => r.id == rackId,
      orElse: () => rackProvider.racks.first,
    );
    return rack.codigo;
  }

  Future<int> _getPortCount(BuildContext context, int equipmentId) async {
    final portProvider = context.read<PortProvider>();
    await portProvider.loadPortsByEquipment(equipmentId);
    return portProvider.ports.length;
  }

  void _showQRCode(BuildContext context, Equipment equipment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QRGeneratorScreen(equipment: equipment),
      ),
    );
  }

  void _navigateToPortMap(BuildContext context, Equipment equipment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PortMapScreen(equipment: equipment),
      ),
    );
  }

  void _navigateToForm(BuildContext context, Equipment? equipment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EquipmentFormScreen(equipment: equipment),
      ),
    );
  }

  void _showEquipmentDetails(BuildContext context, Equipment equipment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(equipment.tipo),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (equipment.fabricante != null)
              _buildDetailRow('Fabricante', equipment.fabricante!),
            if (equipment.modelo != null)
              _buildDetailRow('Modelo', equipment.modelo!),
            if (equipment.numeroSerie != null)
              _buildDetailRow('Nº Série', equipment.numeroSerie!),
            _buildDetailRow('Posição', '${equipment.posicaoU}U'),
            _buildDetailRow('Altura', '${equipment.quantidadeU}U'),
            _buildDetailRow('Status', equipment.status),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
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

  void _confirmDelete(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: const Text('Deseja realmente excluir este equipamento?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<EquipmentProvider>().deleteEquipment(id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}
