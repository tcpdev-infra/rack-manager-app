import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../../domain/entities/rack.dart';
import '../providers/rack_provider.dart';

class RackFormScreen extends StatefulWidget {
  final Rack? rack;

  const RackFormScreen({Key? key, this.rack}) : super(key: key);

  @override
  State<RackFormScreen> createState() => _RackFormScreenState();
}

class _RackFormScreenState extends State<RackFormScreen> {
  bool isLoading = false;
  final _formKey = GlobalKey<FormState>();
  final _codigoController = TextEditingController();
  final _localizacaoController = TextEditingController();
  final _alturaUController = TextEditingController();
  String _statusSelecionado = 'Ativo';
  final ImagePicker _picker = ImagePicker();
  String? _fotoBase64;
  Uint8List? _fotoBytes;

  bool get isEditing => widget.rack != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _codigoController.text = widget.rack!.codigo;
      _localizacaoController.text = widget.rack!.localizacao;
      _alturaUController.text = widget.rack!.alturaU.toString();
      _statusSelecionado = widget.rack!.status;
      if (widget.rack!.fotoBase64 != null) {
        _fotoBase64 = widget.rack!.fotoBase64;
        _fotoBytes = base64Decode(widget.rack!.fotoBase64!);
      }
    }
  }

  @override
  void dispose() {
    _codigoController.dispose();
    _localizacaoController.dispose();
    _alturaUController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Rack' : 'Novo Rack'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _codigoController,
              decoration: const InputDecoration(
                labelText: 'Código do Rack *',
                hintText: 'Ex: RACK-01',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.label),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Campo obrigatório';
                }
                if (value.length < 3) {
                  return 'Código deve ter no mínimo 3 caracteres';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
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
                            'Adicionar Foto do Rack',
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
            TextFormField(
              controller: _localizacaoController,
              decoration: const InputDecoration(
                labelText: 'Localização *',
                hintText: 'Ex: Sala de Servidores - Andar 2',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Campo obrigatório';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _alturaUController,
              decoration: const InputDecoration(
                labelText: 'Altura (em Us) *',
                hintText: 'Ex: 42',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.height),
                suffixText: 'U',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Campo obrigatório';
                }
                final altura = int.tryParse(value);
                if (altura == null || altura <= 0) {
                  return 'Digite um número válido';
                }
                if (altura > 52) {
                  return 'Altura máxima é 52U';
                }
                return null;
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
              onPressed: isLoading ? null : _saveRack,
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

  void _saveRack() async {
    if (!_formKey.currentState!.validate() || isLoading) {
      return;
    }
    setState(() => isLoading = true);

    final rack = Rack(
      id: isEditing ? widget.rack!.id : null,
      codigo: _codigoController.text.trim(),
      localizacao: _localizacaoController.text.trim(),
      alturaU: int.parse(_alturaUController.text),
      status: _statusSelecionado,
      fotoBase64: _fotoBase64,
    );
    final provider = context.read<RackProvider>();

    // VERIFICAR DUPLICIDADE
    if (!isEditing && provider.racks.any((r) => r.codigo == rack.codigo)) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Já existe um rack com este código.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    bool success;
    if (isEditing) {
      success = await provider.updateRack(rack);
    } else {
      success = await provider.addRack(rack);
    }

    setState(() => isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing
              ? 'Rack atualizado com sucesso!'
              : 'Rack cadastrado com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erro ao salvar rack'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
