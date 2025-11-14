import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../equipments/domain/entities/equipment.dart';
import '../../domain/entities/port.dart';
import '../providers/port_provider.dart';

class PortFormScreen extends StatefulWidget {
  final Equipment equipment;
  final Port? port;

  const PortFormScreen({
    Key? key,
    required this.equipment,
    this.port,
  }) : super(key: key);

  @override
  State<PortFormScreen> createState() => _PortFormScreenState();
}

class _PortFormScreenState extends State<PortFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _numeroPortaController = TextEditingController();
  final _conexaoDestinoController = TextEditingController();

  String _tipoPortaSelecionado = 'RJ45';
  String _statusSelecionado = 'Livre';
  String? _velocidadeSelecionada = '1Gbps';

  final List<String> _tiposPorta = ['RJ45', 'SFP', 'SFP+', 'QSFP', 'Fibra'];
  final List<String> _velocidades = [
    '100Mbps',
    '1Gbps',
    '10Gbps',
    '25Gbps',
    '40Gbps',
    '100Gbps'
  ];

  bool get isEditing => widget.port != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _numeroPortaController.text = widget.port!.numeroPorta.toString();
      _tipoPortaSelecionado = widget.port!.tipoPorta;
      _statusSelecionado = widget.port!.status;
      _velocidadeSelecionada = widget.port!.velocidade;
      _conexaoDestinoController.text = widget.port!.conexaoDestino ?? '';
    }
  }

  @override
  void dispose() {
    _numeroPortaController.dispose();
    _conexaoDestinoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Porta' : 'Nova Porta'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Equipamento: ${widget.equipment.tipo}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (widget.equipment.modelo != null)
                      Text('Modelo: ${widget.equipment.modelo}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _numeroPortaController,
              decoration: const InputDecoration(
                labelText: 'Número da Porta *',
                hintText: 'Ex: 1, 2, 3...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.tag),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Campo obrigatório';
                }
                final num = int.tryParse(value);
                if (num == null || num <= 0) {
                  return 'Digite um número válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _tipoPortaSelecionado,
              decoration: const InputDecoration(
                labelText: 'Tipo de Porta',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: _tiposPorta.map((tipo) {
                return DropdownMenuItem(value: tipo, child: Text(tipo));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _tipoPortaSelecionado = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _statusSelecionado,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.info),
              ),
              items: const [
                DropdownMenuItem(value: 'Livre', child: Text('Livre')),
                DropdownMenuItem(value: 'Conectado', child: Text('Conectado')),
                DropdownMenuItem(
                    value: 'Desabilitado', child: Text('Desabilitado')),
              ],
              onChanged: (value) {
                setState(() {
                  _statusSelecionado = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _velocidadeSelecionada,
              decoration: const InputDecoration(
                labelText: 'Velocidade',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.speed),
              ),
              items: _velocidades.map((vel) {
                return DropdownMenuItem(value: vel, child: Text(vel));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _velocidadeSelecionada = value;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _conexaoDestinoController,
              decoration: const InputDecoration(
                labelText: 'Conexão Destino',
                hintText: 'Ex: Switch-Core Porta 10, Servidor-Web eth0',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.link),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (isEditing)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _confirmDelete,
                      icon: const Icon(Icons.delete),
                      label: const Text('Excluir'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                if (isEditing) const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _savePort,
                    icon: const Icon(Icons.save),
                    label: Text(isEditing ? 'Atualizar' : 'Salvar'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _savePort() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final port = Port(
      id: isEditing ? widget.port!.id : null,
      equipmentId: widget.equipment.id!,
      numeroPorta: int.parse(_numeroPortaController.text),
      tipoPorta: _tipoPortaSelecionado,
      status: _statusSelecionado,
      velocidade: _velocidadeSelecionada,
      conexaoDestino: _conexaoDestinoController.text.isEmpty
          ? null
          : _conexaoDestinoController.text,
    );

    final provider = context.read<PortProvider>();
    bool success;

    if (isEditing) {
      success = await provider.updatePort(port);
    } else {
      success = await provider.addPort(port);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Porta atualizada com sucesso!'
                : 'Porta cadastrada com sucesso!',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erro ao salvar porta'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: const Text('Deseja realmente excluir esta porta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<PortProvider>().deletePort(widget.port!.id!);
              Navigator.pop(context);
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
