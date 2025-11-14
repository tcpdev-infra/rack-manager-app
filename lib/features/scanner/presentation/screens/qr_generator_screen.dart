import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../racks/domain/entities/rack.dart';
import '../../../equipments/domain/entities/equipment.dart';

class QRGeneratorScreen extends StatelessWidget {
  final Rack? rack;
  final Equipment? equipment;

  const QRGeneratorScreen({
    Key? key,
    this.rack,
    this.equipment,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String qrData = _generateQRData();
    final String title = _getTitle();
    final String subtitle = _getSubtitle();

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ícone
              Icon(
                rack != null ? Icons.dns : Icons.devices,
                size: 60,
                color: rack != null ? Colors.blue : Colors.green,
              ),
              const SizedBox(height: 16),

              // Título
              Text(
                title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // Subtítulo
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // QR Code
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  size: 280.0,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 24),

              // Informação do QR Code
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Dados do QR Code:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      qrData,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Instruções
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.info_outline, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Como usar:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                          '1. Tire um print desta tela ou baixe o QR Code'),
                      const SizedBox(height: 8),
                      const Text(
                          '2. Imprima e cole no equipamento/rack físico'),
                      const SizedBox(height: 8),
                      const Text(
                          '3. Use o scanner do app para acessar rapidamente'),
                      const SizedBox(height: 8),
                      const Text(
                          '4. O QR Code abrirá automaticamente os detalhes'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Botão para fechar
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.check),
                label: const Text('Fechar'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _generateQRData() {
    if (rack != null) {
      return 'RACK:${rack!.id}';
    } else if (equipment != null) {
      return 'EQUIPMENT:${equipment!.id}';
    }
    return 'UNKNOWN';
  }

  String _getTitle() {
    if (rack != null) {
      return rack!.codigo;
    } else if (equipment != null) {
      return equipment!.tipo;
    }
    return 'Desconhecido';
  }

  String _getSubtitle() {
    if (rack != null) {
      return rack!.localizacao;
    } else if (equipment != null) {
      return equipment!.modelo ?? 'Sem modelo';
    }
    return '';
  }
}
