import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'controllers/location_controller.dart';
import 'screens/search_screen.dart';
import 'services/api_client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final LocationController _locationController;
  late final ApiClient _apiClient;

  @override
  void initState() {
    super.initState();
    _locationController = LocationController();
    _apiClient = ApiClient();
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: SearchScreen(
        api: _apiClient,
        currentConditionsApi: _apiClient,
        dailyForecastApi: _apiClient,
        hourlyForecastApi: _apiClient,
        locationController: _locationController,
      ),
    );
  }
}
