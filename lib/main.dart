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
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: fog,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          foregroundColor: ink,
          side: const BorderSide(color: Color(0xffb6c8be)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        foregroundColor: ink,
        centerTitle: false,
        scrolledUnderElevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 56),
          backgroundColor: ink,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: result.hasError
                ? startupError(onRetry: () => setState(() => future = load()))
                : const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        semanticsLabel: 'Oyun açılıyor',
                      ),
                      SizedBox(height: 16),
                      Text('Kayıtlar yükleniyor…'),
                    ],
                  ),
          ),
        ),
      );
    },
  );
}

Widget startupError({required VoidCallback onRetry}) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    const Icon(Icons.storage_rounded, size: 46, color: rust),
    const SizedBox(height: 16),
    const Text(
      'Kayıtlar açılamadı',
      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
    ),
    const Text(
      'Cihazın boş alanını kontrol edip tekrar dene.',
      textAlign: TextAlign.center,
    ),
    const SizedBox(height: 20),
    FilledButton(onPressed: onRetry, child: const Text('Tekrar dene')),
  ],
);
