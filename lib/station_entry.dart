import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'game.dart';
import 'campus_art.dart';

class StationEntry extends StatefulWidget {
  const StationEntry({super.key, required this.camera, required this.activate});
  final bool camera;
  final Future<void> Function(String) activate;
  @override
  State<StationEntry> createState() => _StationEntryState();
}

class _StationEntryState extends State<StationEntry> {
  final input = TextEditingController();
  late bool camera = widget.camera;
  bool busy = false;
  String? problem;
  int attempt = 0;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> send(String? code) async {
    if (!mounted || busy) return;
    if (code == null || code.trim().isEmpty) {
      setState(
        () => problem = camera ? 'Kart okunamadı.' : 'Karttaki kodu yaz.',
      );
      return;
    }
    setState(() {
      busy = true;
      problem = null;
    });
    try {
      await widget.activate(code);
      if (mounted) Navigator.pop(context, code);
    } on GameError catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          problem = e.message;
        });
      }
    }
  }

  void change(bool useCamera) {
    setState(() {
      attempt++;
      camera = useCamera;
      problem = null;
    });
  }

  Widget message(IconData icon, String title, String body) => Semantics(
    liveRegion: true,
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: const Color(0xffffe7d4),
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Icon(icon, color: rust, size: 38),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: ink, fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => change(true),
            icon: const Icon(Icons.refresh),
            label: const Text('Tekrar dene'),
          ),
        ],
      ),
    ),
  );

  Widget cameraView() => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: AspectRatio(
      aspectRatio: 1,
      child: MobileScanner(
        key: ValueKey(attempt),
        placeholderBuilder: (_) => const Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Kamera hazırlanıyor',
          ),
        ),
        errorBuilder: (_, error) {
          final denied =
              error.errorCode == MobileScannerErrorCode.permissionDenied;
          return SingleChildScrollView(
            child: message(
              Icons.no_photography_outlined,
              denied ? 'Kamera izni kapalı' : 'Kamera açılamadı',
              denied
                  ? 'Ayarlar’dan kamera iznini aç veya karttaki kodu elle gir.'
                  : 'Kamerayı kullanan uygulamaları kapat veya kodu elle gir.',
            ),
          );
        },
        overlayBuilder: (_, _) => Center(
          child: FractionallySizedBox(
            widthFactor: .72,
            heightFactor: .72,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: gold, width: 3),
              ),
            ),
          ),
        ),
        onDetect: (capture) {
          if (!camera || busy || problem != null || !mounted) return;
          for (final item in capture.barcodes) {
            if (item.format == BarcodeFormat.qrCode) {
              send(item.rawValue);
              return;
            }
          }
        },
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(camera ? 'QR tara' : 'Kod gir')),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              Text(
                camera ? 'Kartı çerçeveye hizala' : 'İstasyon kodunu yaz',
                style: const TextStyle(
                  color: ink,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                camera
                    ? 'Görev, QR kodu okunduğunda açılır.'
                    : 'Kodu kartın altında bulabilirsin. Kısa çizgiyi de yaz.',
                style: const TextStyle(color: ink, fontSize: 16, height: 1.45),
              ),
              const SizedBox(height: 22),
              if (busy)
                const Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'İstasyon kontrol ediliyor',
                  ),
                )
              else if (camera) ...[
                if (problem == null)
                  cameraView()
                else
                  message(Icons.qr_code_2, 'İstasyon açılamadı', problem!),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => change(false),
                  icon: const Icon(Icons.keyboard_outlined),
                  label: const Text('Kod gir'),
                ),
              ] else ...[
                TextField(
                  controller: input,
                  autofocus: true,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  enableSuggestions: false,
                  onSubmitted: send,
                  onChanged: (_) {
                    if (problem != null) setState(() => problem = null);
                  },
                  decoration: InputDecoration(
                    labelText: 'İstasyon kodu',
                    hintText: 'KA1-T…',
                    errorMaxLines: 5,
                    errorText: problem,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () => send(input.text),
                  child: const Text('İstasyona git'),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => change(true),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('QR tara'),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
