import 'package:flutter/material.dart';
import 'package:path/path.dart' as paths;
import 'package:sqflite/sqflite.dart';
import 'campus_art.dart';
import 'content.dart';
import 'storage.dart';
import 'screens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, this.model});
  final GameViewModel? model;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Kampüs Avı',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: teal,
        primary: ink,
        surface: paper,
      ),
      scaffoldBackgroundColor: paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        foregroundColor: ink,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 54),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
    ),
    home: model == null ? const Bootstrap() : PlayView(vm: model!),
  );
}

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});
  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  Future<GameViewModel> load() async {
    final scenario = campus();
    final db = await SqlGames.open(
      databaseFactory,
      paths.join(await getDatabasesPath(), 'campus1.db'),
      scenario,
    );
    return GameViewModel(db, scenario, await db.load());
  }

  late Future<GameViewModel> future = load();
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: future,
    builder: (context, result) {
      if (result.hasData) return PlayView(vm: result.data!);
      return Scaffold(
        body: Center(
          child: result.hasError
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Oyun kayıtları açılamadı.'),
                    TextButton(
                      onPressed: () => setState(() => future = load()),
                      child: const Text('Tekrar dene'),
                    ),
                  ],
                )
              : const CircularProgressIndicator(),
        ),
      );
    },
  );
}
