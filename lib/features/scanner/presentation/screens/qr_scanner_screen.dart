import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../../equipments/presentation/providers/equipment_provider.dart';
import '../../../racks/presentation/providers/rack_provider.dart';
import '../../../equipments/presentation/screens/equipment_form_screen.dart';
import '../../../racks/presentation/screens/rack_form_screen.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({Key? key}) : super(key: key);

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  MobileScannerController cameraController = MobileScannerController();
  bool _isProcessing = false;

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear QR Code'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => cameraController.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => cameraController.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              if (!_isProcessing) {
                _handleBarcode(capture);
              }
            },
          ),
          _buildScanArea(),
          _buildInstructions(),
        ],
      ),
    );
  }

  Widget _buildScanArea() {
    return Center(
      child: Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white, width: 3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          children: [
            _buildCorner(Alignment.topLeft, isTop: true, isLeft: true),
            _buildCorner(Alignment.topRight, isTop: true, isLeft: false),
            _buildCorner(Alignment.bottomLeft, isTop: false, isLeft: true),
            _buildCorner(Alignment.bottomRight, isTop: false, isLeft: false),
          ],
        ),
      ),
    );
  }

  Widget _buildCorner(Alignment alignment,
      {required bool isTop, required bool isLeft}) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          border: Border(
            top: isTop
                ? const BorderSide(color: Colors.green, width: 4)
                : BorderSide.none,
            bottom: !isTop
                ? const BorderSide(color: Colors.green, width: 4)
                : BorderSide.none,
            left: isLeft
                ? const BorderSide(color: Colors.green, width: 4)
                : BorderSide.none,
            right: !isLeft
                ? const BorderSide(color: Colors.green, width: 4)
                : BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Positioned(
      bottom: 50,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.qr_code_scanner, color: Colors.white, size: 40),
            SizedBox(height: 8),
            Text(
              'Posicione o QR Code dentro da área',
              style: TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4),
            Text(
              'O scanner detectará automaticamente',
              style: TextStyle(color: Colors.white70, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleBarcode(BarcodeCapture capture) async {
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    setState(() {
      _isProcessing = true;
    });

    final String? code = barcodes.first.rawValue;
    if (code == null) {
      setState(() {
        _isProcessing = false;
      });
      return;
    }

    // Pausar a câmera
    await cameraController.stop();

    // Processar o QR code
    await _processQRCode(code);

    setState(() {
      _isProcessing = false;
    });
  }

  Future<void> _processQRCode(String code) async {
    final parts = code.split(':');

    if (parts.length != 2) {
      _showError('QR Code inválido. Formato esperado: RACK:ID ou EQUIPMENT:ID');
      return;
    }

    final type = parts[0].toUpperCase();
    final id = int.tryParse(parts[1]);

    if (id == null) {
      _showError('ID inválido no QR Code');
      return;
    }

    if (type == 'RACK') {
      await _openRack(id);
    } else if (type == 'EQUIPMENT') {
      await _openEquipment(id);
    } else {
      _showError('Tipo desconhecido: $type. Use RACK ou EQUIPMENT');
    }
  }

  Future<void> _openRack(int id) async {
    final rackProvider = context.read<RackProvider>();
    await rackProvider.loadRacks();

    final rack = rackProvider.racks.where((r) => r.id == id).firstOrNull;

    if (rack == null) {
      _showError('Rack não encontrado (ID: $id)');
      return;
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.dns, color: Colors.blue),
            const SizedBox(width: 8),
            Expanded(child: Text(rack.codigo)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Localização', rack.localizacao),
            _buildInfoRow('Altura', '${rack.alturaU}U'),
            _buildInfoRow('Status', rack.status),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Fechar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RackFormScreen(rack: rack),
                ),
              );
            },
            child: const Text('Editar'),
          ),
        ],
      ),
    );
  }

  Future<void> _openEquipment(int id) async {
    final equipmentProvider = context.read<EquipmentProvider>();
    await equipmentProvider.loadEquipments();

    final equipment =
        equipmentProvider.equipments.where((e) => e.id == id).firstOrNull;

    if (equipment == null) {
      _showError('Equipamento não encontrado (ID: $id)');
      return;
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.devices, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(child: Text(equipment.tipo)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (equipment.fabricante != null)
              _buildInfoRow('Fabricante', equipment.fabricante!),
            if (equipment.modelo != null)
              _buildInfoRow('Modelo', equipment.modelo!),
            _buildInfoRow('Posição', '${equipment.posicaoU}U'),
            _buildInfoRow('Altura', '${equipment.quantidadeU}U'),
            _buildInfoRow('Status', equipment.status),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Fechar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      EquipmentFormScreen(equipment: equipment),
                ),
              );
            },
            child: const Text('Editar'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error, color: Colors.red),
            SizedBox(width: 8),
            Text('Erro'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              cameraController.start();
            },
            child: const Text('Tentar Novamente'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}
