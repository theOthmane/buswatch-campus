import 'package:material_ui/material_ui.dart';

import 'data/bus_repository.dart';
import 'data/db_helper.dart';
import 'data/demo_seeder.dart';
import 'screens/home_screen.dart';
import 'theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DBHelper.instance.database;
  await DemoSeeder.seed();

  runApp(const BusWatchApp());
}

class BusWatchApp extends StatefulWidget {
  const BusWatchApp({super.key});

  @override
  State<BusWatchApp> createState() => _BusWatchAppState();
}

class _BusWatchAppState extends State<BusWatchApp> {
  final BusRepository _repository = BusRepository();

  @override
  void dispose() {
    _repository.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BusWatch Campus',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryBlue),
        scaffoldBackgroundColor: AppColors.pageBackground,
        useMaterial3: true,
      ),
      home: HomeScreen(repository: _repository),
    );
  }
}
