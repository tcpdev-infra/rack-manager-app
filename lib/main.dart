import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/racks/presentation/providers/rack_provider.dart';
import 'features/equipments/presentation/providers/equipment_provider.dart';
import 'features/ports/presentation/providers/port_provider.dart';
import 'features/history/presentation/providers/history_provider.dart';
import 'features/alerts/presentation/providers/alert_provider.dart';
import 'core/navigation/main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const RackManagerApp());
}

class RackManagerApp extends StatelessWidget {
  const RackManagerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => HistoryProvider()),
        ChangeNotifierProvider(create: (context) => AlertProvider()),
        ChangeNotifierProxyProvider<HistoryProvider, RackProvider>(
          create: (context) => RackProvider(),
          update: (context, history, rack) {
            rack ??= RackProvider();
            rack.setHistoryProvider(history);
            return rack;
          },
        ),
        ChangeNotifierProxyProvider<HistoryProvider, EquipmentProvider>(
          create: (context) => EquipmentProvider(),
          update: (context, history, equipment) {
            equipment ??= EquipmentProvider();
            equipment.setHistoryProvider(history);
            return equipment;
          },
        ),
        ChangeNotifierProxyProvider<HistoryProvider, PortProvider>(
          create: (context) => PortProvider(),
          update: (context, history, port) {
            port ??= PortProvider();
            port.setHistoryProvider(history);
            return port;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Rack Manager',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const MainNavigation(),
      ),
    );
  }
}
