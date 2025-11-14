import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/history_entry.dart';
import '../providers/history_provider.dart';

class HistoryScreen extends StatefulWidget {
  final String? entityType;
  final int? entityId;

  const HistoryScreen({
    Key? key,
    this.entityType,
    this.entityId,
  }) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filterType = 'all';

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final provider = context.read<HistoryProvider>();
    if (widget.entityType != null && widget.entityId != null) {
      await provider.loadByEntity(widget.entityType!, widget.entityId!);
    } else {
      await provider.loadEntries(limit: 100);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.entityType != null
              ? 'Histórico - ${_getEntityTypeName(widget.entityType!)}'
              : 'Histórico de Alterações',
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _filterType = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('Todas')),
              const PopupMenuItem(value: 'create', child: Text('Criações')),
              const PopupMenuItem(value: 'update', child: Text('Atualizações')),
              const PopupMenuItem(value: 'delete', child: Text('Exclusões')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadHistory,
          ),
        ],
      ),
      body: Consumer<HistoryProvider>(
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
                    onPressed: _loadHistory,
                    child: const Text('Tentar Novamente'),
                  ),
                ],
              ),
            );
          }

          final filteredEntries = _filterType == 'all'
              ? provider.entries
              : provider.entries.where((e) => e.action == _filterType).toList();

          if (filteredEntries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.history, size: 100, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Nenhum registro no histórico',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: filteredEntries.length,
            itemBuilder: (context, index) {
              final entry = filteredEntries[index];
              return _buildHistoryCard(entry);
            },
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(HistoryEntry entry) {
    final color = _getActionColor(entry.action);
    final icon = _getActionIcon(entry.action);
    final date = DateTime.parse(entry.timestamp);
    final formattedDate = DateFormat('dd/MM/yyyy HH:mm:ss').format(date);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(
          _getActionTitle(entry),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${_getEntityTypeName(entry.entityType)} #${entry.entityId}',
              style: TextStyle(color: Colors.grey[700]),
            ),
            if (entry.fieldChanged != null) ...[
              const SizedBox(height: 4),
              Text(
                'Campo: ${entry.fieldChanged}',
                style: const TextStyle(fontSize: 12),
              ),
              if (entry.oldValue != null || entry.newValue != null) ...[
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (entry.oldValue != null)
                      Expanded(
                        child: Text(
                          'De: ${_truncate(entry.oldValue!, 20)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.red[700],
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    if (entry.oldValue != null && entry.newValue != null)
                      const Icon(Icons.arrow_forward, size: 12),
                    if (entry.newValue != null)
                      Expanded(
                        child: Text(
                          'Para: ${_truncate(entry.newValue!, 20)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.green[700],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.access_time, size: 12, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  formattedDate,
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
                if (entry.userName != null) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.person, size: 12, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    entry.userName!,
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  ),
                ],
              ],
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  Color _getActionColor(String action) {
    switch (action.toLowerCase()) {
      case 'create':
        return Colors.green;
      case 'update':
        return Colors.blue;
      case 'delete':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getActionIcon(String action) {
    switch (action.toLowerCase()) {
      case 'create':
        return Icons.add_circle;
      case 'update':
        return Icons.edit;
      case 'delete':
        return Icons.delete;
      default:
        return Icons.history;
    }
  }

  String _getActionTitle(HistoryEntry entry) {
    switch (entry.action.toLowerCase()) {
      case 'create':
        return 'Criado';
      case 'update':
        return 'Atualizado';
      case 'delete':
        return 'Excluído';
      default:
        return entry.action;
    }
  }

  String _getEntityTypeName(String type) {
    switch (type.toLowerCase()) {
      case 'rack':
        return 'Rack';
      case 'equipment':
        return 'Equipamento';
      case 'port':
        return 'Porta';
      default:
        return type;
    }
  }

  String _truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
}
