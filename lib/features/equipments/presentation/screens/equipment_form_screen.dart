import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../../domain/entities/equipment.dart';
import '../providers/equipment_provider.dart';
import '../../../racks/domain/entities/rack.dart';
import '../../../racks/presentation/providers/rack_provider.dart';

class EquipmentFormScreen extends StatefulWidget {
  final Equipment? equipment;

  const EquipmentFormScreen({Key? key, this.equipment}) : super(key: key);

  @override
  State<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends State<EquipmentFormScreen> {
  bool isLoading = false;
  final _formKey = GlobalKey<FormState>();
  final _fabricanteController = TextEditingController();
  final _modeloController = TextEditingController();
  final _numeroSerieController = TextEditingController();
  final _posicaoUController = TextEditingController();
  final _quantidadeUController = TextEditingController();

  String _tipoSelecionado = 'Servidor';
  String _statusSelecionado = 'Ativo';
  int? _rackSelecionado;

  final ImagePicker _picker = ImagePicker();
  String? _fotoBase64;
  Uint8List? _fotoBytes;

  final List<String> _tipos = [
    'Servidor',
    'Switch',
    'Patch Panel',
    'Roteador',
    'Firewall',
    'Storage',
    'UPS',
    'Outro',
  ];

  bool get isEditing => widget.equipment != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _tipoSelecionado = widget.equipment!.tipo;
      _fabricanteController.text = widget.equipment!.fabricante ?? '';
      _modeloController.text = widget.equipment!.modelo ?? '';
      _numeroSerieController.text = widget.equipment!.numeroSerie ?? '';
      _posicaoUController.text = widget.equipment!.posicaoU.toString();
      _quantidadeUController.text = widget.equipment!.quantidadeU.toString();
      _statusSelecionado = widget.equipment!.status;
      _rackSelecionado = widget.equipment!.rackId;

      if (widget.equipment!.fotoBase64 != null) {
        _fotoBase64 = widget.equipment!.fotoBase64;
        _fotoBytes = base64Decode(widget.equipment!.fotoBase64!);
      }
    }
  }

  @override
  void dispose() {
    _fabricanteController.dispose();
    _modeloController.dispose();
    _numeroSerieController.dispose();
    _posicaoUController.dispose();
    _quantidadeUController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _fotoBytes = bytes;
          _fotoBase64 = base64Encode(bytes);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao selecionar imagem: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _fotoBytes = bytes;
          _fotoBase64 = base64Encode(bytes);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao tirar foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removePhoto() {
    setState(() {
      _fotoBytes = null;
      _fotoBase64 = null;
    });
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Escolher da Galeria'),
              onTap: () {
                Navigator.pop(context);
                _pickImage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tirar Foto'),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
            if (_fotoBytes != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Remover Foto'),
                onTap: () {
                  Navigator.pop(context);
                  _removePhoto();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Equipamento' : 'Novo Equipamento'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Dropdown de Tipo
            DropdownButtonFormField<String>(
              value: _tipoSelecionado,
              decoration: const InputDecoration(
                labelText: 'Tipo de Equipamento *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: _tipos.map((tipo) {
                return DropdownMenuItem(value: tipo, child: Text(tipo));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _tipoSelecionado = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // ADICIONE ESTE WIDGET DE FOTO
            GestureDetector(
              onTap: _showPhotoOptions,
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[400]!),
                ),
                child: _fotoBytes != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              _fotoBytes!,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: CircleAvatar(
                              backgroundColor: Colors.black54,
                              child: IconButton(
                                icon:
                                    const Icon(Icons.edit, color: Colors.white),
                                onPressed: _showPhotoOptions,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo,
                              size: 60, color: Colors.grey[600]),
                          const SizedBox(height: 8),
                          Text(
                            'Adicionar Foto',
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Toque para selecionar ou tirar uma foto',
                            style: TextStyle(
                                color: Colors.grey[500], fontSize: 12),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),

            // Dropdown de Rack
            Consumer<RackProvider>(
              builder: (context, rackProvider, child) {
                if (rackProvider.racks.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Nenhum rack cadastrado. Cadastre um rack primeiro.',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }

                return DropdownButtonFormField<int>(
                  value: _rackSelecionado,
                  decoration: const InputDecoration(
                    labelText: 'Rack *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.dns),
                  ),
                  items: rackProvider.racks.map((Rack rack) {
                    return DropdownMenuItem<int>(
                      value: rack.id,
                      child: Text('${rack.codigo} - ${rack.localizacao}'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _rackSelecionado = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Selecione um rack';
                    }
                    return null;
                  },
                );
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _fabricanteController,
              decoration: const InputDecoration(
                labelText: 'Fabricante',
                hintText: 'Ex: Dell, HP, Cisco',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _modeloController,
              decoration: const InputDecoration(
                labelText: 'Modelo',
                hintText: 'Ex: PowerEdge R740',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.info),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _numeroSerieController,
              decoration: const InputDecoration(
                labelText: 'Número de Série',
                hintText: 'Ex: SN123456789',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.numbers),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _posicaoUController,
                    decoration: const InputDecoration(
                      labelText: 'Posição Inicial *',
                      hintText: 'Ex: 10',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.vertical_align_top),
                      suffixText: 'U',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Campo obrigatório';
                      }
                      final posicao = int.tryParse(value);
                      if (posicao == null || posicao <= 0) {
                        return 'Digite um número válido';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _quantidadeUController,
                    decoration: const InputDecoration(
                      labelText: 'Altura *',
                      hintText: 'Ex: 2',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.height),
                      suffixText: 'U',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Campo obrigatório';
                      }
                      final quantidade = int.tryParse(value);
                      if (quantidade == null || quantidade <= 0) {
                        return 'Digite um número válido';
                      }
                      if (quantidade > 10) {
                        return 'Máximo 10U';
                      }
                      return null;
                    },
                  ),
                ),
              ],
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
                DropdownMenuItem(value: 'Ativo', child: Text('Ativo')),
                DropdownMenuItem(value: 'Inativo', child: Text('Inativo')),
                DropdownMenuItem(
                    value: 'Manutenção', child: Text('Manutenção')),
              ],
              onChanged: (value) {
                setState(() {
                  _statusSelecionado = value!;
                });
              },
            ),
            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: isLoading ? null : _saveEquipment,
              icon: isLoading
                  ? CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2)
                  : Icon(Icons.save),
              label: Text(isEditing ? 'Atualizar' : 'Salvar'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveEquipment() async {
    if (!_formKey.currentState!.validate() || isLoading) {
      return;
    }
    if (_rackSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione um rack'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() => isLoading = true);

    final equipment = Equipment(
      id: isEditing ? widget.equipment!.id : null,
      rackId: _rackSelecionado!,
      tipo: _tipoSelecionado,
      fabricante: _fabricanteController.text.isEmpty
          ? null
          : _fabricanteController.text,
      modelo: _modeloController.text.isEmpty ? null : _modeloController.text,
      numeroSerie: _numeroSerieController.text.isEmpty
          ? null
          : _numeroSerieController.text,
      posicaoU: int.parse(_posicaoUController.text),
      quantidadeU: int.parse(_quantidadeUController.text),
      status: _statusSelecionado,
      fotoBase64: _fotoBase64,
    );
    final provider = context.read<EquipmentProvider>();

    // PREVINE DUPLICIDADE PELO NÚMERO DE SÉRIE, MODELO OU RACK (ajuste conforme sua lógica)
    if (!isEditing &&
        provider.equipments.any((e) =>
            e.numeroSerie == equipment.numeroSerie &&
            e.rackId == equipment.rackId)) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Já existe um equipamento com este número de série neste rack.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    bool success;
    if (isEditing) {
      success = await provider.updateEquipment(equipment);
    } else {
      success = await provider.addEquipment(equipment);
    }

    setState(() => isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing
              ? 'Equipamento atualizado com sucesso!'
              : 'Equipamento cadastrado com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erro ao salvar equipamento'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
