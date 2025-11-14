import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/alert.dart';
import '../providers/alert_provider.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({Key? key}) : super(key: key);

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AlertProvider>().loadAlerts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas do Sistema'),
      ),
      body: Consumer<AlertProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.alerts.isEmpty) {
            return const Center(
              child: Text('Nenhum alerta ativo'),
            );
          }

          return ListView.builder(
            itemCount: provider.alerts.length,
            itemBuilder: (context, index) {
              final alert = provider.alerts[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.warning, color: Colors.orange),
                  title: Text(alert.title),
                  subtitle: Text(alert.message),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
