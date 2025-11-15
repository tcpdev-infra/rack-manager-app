import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/rack.dart';
import '../providers/rack_provider.dart';
import 'rack_form_screen.dart';
import 'rack_detail_screen.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../../../scanner/presentation/screens/qr_scanner_screen.dart';

class RackListScreen extends StatefulWidget {
  const RackListScreen({Key? key}) : super(key: key);

  @override
  State<RackListScreen> createState() => _RackListScreenState();
}

class _RackListScreenState extends State<RackListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RackProvider>().loadRacks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerenciamento de Racks'),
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
                hintText: 'Buscar por código ou localização',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                context.read<RackProvider>().searchRacks(value);
              },
            ),
          ),
        ),
      ),
      body: Consumer<RackProvider>(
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
                    onPressed: () => provider.loadRacks(),
                    child: const Text('Tentar Novamente'),
                  ),
                ],
              ),
            );
          }

          if (provider.racks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.dns, size: 100, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Nenhum rack cadastrado',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: provider.racks.length,
            padding: const EdgeInsets.all(8),
            itemBuilder: (context, index) {
              final rack = provider.racks[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Foto/avatar do rack
                      rack.fotoBase64 != null
                          ? CircleAvatar(
                              radius: 25,
                              backgroundImage:
                                  MemoryImage(base64Decode(rack.fotoBase64!)),
                            )
                          : CircleAvatar(
                              backgroundColor: _getColorByStatus(rack.status),
                              child: const Icon(Icons.dns, color: Colors.white),
                            ),
                      const SizedBox(width: 12),

                      // Informações do rack
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rack.codigo,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(rack.localizacao,
                                overflow: TextOverflow.ellipsis),
                            Text('Status: ${rack.status}',
                                style: TextStyle(
                                    color: _getColorByStatus(rack.status))),
                          ],
                        ),
                      ),

                      // Ícones de ação
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _navigateToForm(context, rack),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmDelete(context, rack.id!),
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
        label: const Text('Novo Rack'),
      ),
    );
  }

  void _navigateToForm(BuildContext context, Rack? rack) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RackFormScreen(rack: rack),
      ),
    );
  }

  Color _getColorByStatus(String status) {
    switch (status.toLowerCase()) {
      case 'ativo':
        return Colors.green;
      case 'manutenção':
        return Colors.orange;
      case 'inativo':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showRackDetails(BuildContext context, Rack rack) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RackDetailScreen(rack: rack),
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
          Text(value),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: const Text('Deseja realmente excluir este rack?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<RackProvider>().deleteRack(id);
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
