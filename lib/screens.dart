import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'game.dart';
import 'storage.dart';
import 'campus_art.dart';

const gap = SizedBox(height: 16);
const heading = TextStyle(
  color: ink,
  fontSize: 28,
  height: 1.15,
  fontWeight: FontWeight.w800,
  letterSpacing: -0.8,
);
const bodyStyle = TextStyle(color: ink, fontSize: 16, height: 1.45);
const small = TextStyle(color: teal, fontWeight: FontWeight.w700, fontSize: 13);

Widget panel(Widget child, {Color color = Colors.white}) => Container(
  width: double.infinity,
  padding: const EdgeInsets.all(18),
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(20),
  ),
  child: child,
);

enum PageMode { home, map, journal, history, task }

class PlayView extends StatefulWidget {
  const PlayView({super.key, required this.vm});
  final GameViewModel vm;
  @override
  State<PlayView> createState() => _PlayViewState();
}

class _PlayViewState extends State<PlayView> {
  GameViewModel get vm => widget.vm;
  Run get run => vm.current!;
  PageMode page = PageMode.home;
  Task? selected;
  final input = TextEditingController();
  String? feedback;
  @override
  void initState() {
    super.initState();
    vm.subscribe(refresh);
  }

  void refresh(Run _) {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    vm.unsubscribe(refresh);
    input.dispose();
    super.dispose();
  }

  void show(PageMode target) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      page = target;
      feedback = null;
      input.clear();
    });
  }

  void problem(GameError e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(e.message)));
  }

  Future<void> start() async {
    if (vm.current != null && !run.finished) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Yeni oyun açılsın mı?'),
          content: const Text(
            'Mevcut puanın geçmişte saklanacak. Bu oyuna geri dönemezsin.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Vazgeç'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Başlat'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    try {
      await vm.start();
      if (mounted) show(PageMode.map);
    } on GameError catch (e) {
      problem(e);
    }
  }

  Future<void> station(bool camera) async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => StationEntry(camera: camera)),
    );
    if (!mounted || code == null) return;
    try {
      await vm.scan(code);
      if (!mounted) return;
      selected = vm.scenario.station(code);
      show(PageMode.task);
    } on GameError catch (e) {
      problem(e);
    }
  }

  Future<void> submit(Task t) async {
    if (input.text.trim().isEmpty) {
      setState(() => feedback = 'Önce bir cevap gir.');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      await vm.answer(t.id, input.text);
      if (!mounted) return;
      setState(
        () => feedback = run.at(t.id).done
            ? null
            : 'Yanlış cevap. Tekrar dene.  −5 puan',
      );
    } on GameError catch (e) {
      problem(e);
    }
  }

  void back() => show(page == PageMode.task ? PageMode.map : PageMode.home);

  @override
  Widget build(BuildContext context) {
    final tab = [
      PageMode.map,
      PageMode.journal,
      PageMode.history,
    ].indexOf(page);
    return PopScope(
      canPop: page == PageMode.home,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: page == PageMode.home
              ? const Icon(Icons.explore, size: 31)
              : BackButton(onPressed: back),
          titleSpacing: 0,
          title: const Text(
            'Kampüs Avı',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          actions: [
            if (vm.current != null)
              Padding(
                padding: const EdgeInsets.only(right: 18),
                child: Text('${run.total} puan', style: small),
              ),
          ],
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 550),
              child: SingleChildScrollView(
                key: ValueKey(page),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: switch (page) {
                    PageMode.home => home(),
                    PageMode.map => route(),
                    PageMode.journal => journal(),
                    PageMode.history => history(),
                    PageMode.task => detail(selected!),
                  },
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: tab < 0
            ? null
            : NavigationBar(
                backgroundColor: Colors.white,
                indicatorColor: const Color(0xffc4ebd9),
                selectedIndex: tab,
                onDestinationSelected: (i) =>
                    show([PageMode.map, PageMode.journal, PageMode.history][i]),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.route_outlined),
                    label: 'Görevler',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.menu_book_rounded),
                    label: 'Günlük',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.history),
                    label: 'Geçmiş',
                  ),
                ],
              ),
      ),
    );
  }

  List<Widget> home() => [
    ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: const AspectRatio(
        aspectRatio: 1.7,
        child: CustomPaint(painter: CampusArt()),
      ),
    ),
    const SizedBox(height: 26),
    const Text('SENARYO 01     /     5 İSTASYON', style: small),
    gap,
    Text(vm.scenario.root.name, style: heading.copyWith(fontSize: 36)),
    const SizedBox(height: 10),
    const Text(
      'Bir araştırma dosyası kayboldu. İstasyonlardaki QR kodlarını tara, iki ipucunu birleştir ve arşivi aç.',
      style: bodyStyle,
    ),
    const SizedBox(height: 24),
    if (vm.current != null) ...[
      FilledButton.icon(
        onPressed: () => show(PageMode.map),
        icon: const Icon(Icons.arrow_forward_rounded),
        label: Text(
          run.finished
              ? 'Sonuçları gör'
              : 'Devam et  ·  ${run.scenario.root.completed(run)}/5',
        ),
      ),
      const SizedBox(height: 10),
    ],
    FilledButton.icon(
      onPressed: start,
      style: vm.current == null
          ? null
          : FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: ink,
            ),
      icon: const Icon(Icons.flag_rounded),
      label: const Text('Yeni oyun'),
    ),
    gap,
    const Text(
      'İpucu −10   •   Yanlış cevap −5   •   En çok 500 puan',
      textAlign: TextAlign.center,
      style: TextStyle(color: ink),
    ),
  ];

  List<Widget> route() {
    final root = vm.scenario.root;
    return [
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              run.finished ? 'Dosyayı buldun!' : 'Kayıp Dosya',
              style: heading.copyWith(color: Colors.white),
            ),
            gap,
            Text(
              run.finished
                  ? 'Toplam ${run.total} / 500 puan'
                  : '${root.completed(run)} / ${root.count} istasyon tamamlandı',
              style: bodyStyle.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: root.completed(run) / root.count,
              backgroundColor: teal,
              color: gold,
              minHeight: 8,
              borderRadius: BorderRadius.circular(6),
            ),
          ],
        ),
        color: ink,
      ),
      gap,
      if (!run.finished)
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => station(true),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('QR tara'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => station(false),
                style: FilledButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: ink,
                ),
                icon: const Icon(Icons.keyboard_outlined),
                label: const Text('Kod gir'),
              ),
            ),
          ],
        )
      else
        FilledButton(onPressed: start, child: const Text('Yeni oyun')),
      for (final group in vm.scenario.groups) ...[
        const SizedBox(height: 22),
        Text(
          '${group.name}   ·   ${group.completed(run)}/${group.count}',
          style: small,
        ),
        const SizedBox(height: 10),
        for (final task in group.children.cast<Task>()) tile(task),
      ],
    ];
  }

  Widget tile(Task task) {
    final state = run.state(task.id);
    final locked = state is Locked;
    final desc = switch (state) {
      Locked(:final requires) => 'Kilitli  ·  Önce ${requires.join(" ve ")}',
      Completed() => 'Tamamlandı  ·  ${run.at(task.id).points} puan',
      Ready() => 'Hazır  ·  Kartı tara',
      Playing() => 'Devam ediyor',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        tileColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: CircleAvatar(
          backgroundColor: locked ? paper : const Color(0xffcfefdd),
          child: Text(
            task.id,
            style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
          ),
        ),
        title: Text(
          task.name,
          style: const TextStyle(color: ink, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(desc),
        trailing: Icon(
          locked
              ? Icons.lock_outline
              : state is Completed
              ? Icons.check_circle
              : Icons.chevron_right,
          color: locked ? Colors.black54 : teal,
        ),
        onTap: locked
            ? null
            : () {
                if (state is Ready) {
                  station(true);
                  return;
                }
                selected = task;
                show(PageMode.task);
              },
      ),
    );
  }

  List<Widget> detail(Task t) {
    final p = run.at(t.id);
    return [
      Text('İSTASYON  /  ${t.id}', style: small),
      gap,
      Text(t.name, style: heading),
      gap,
      if (p.done) ...[
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.check_circle, color: teal, size: 36),
              gap,
              Text(
                'Tamamlandı  •  ${p.points} puan',
                style: heading.copyWith(fontSize: 21),
              ),
              gap,
              Text(t.note, style: bodyStyle),
              gap,
              Text(
                '${p.wrong} yanlış   ·   ${p.used.length} ipucu',
                style: small,
              ),
            ],
          ),
        ),
        gap,
        FilledButton(
          onPressed: () => show(PageMode.map),
          child: Text(run.finished ? 'Sonuçları gör' : 'Görevlere dön'),
        ),
      ] else ...[
        panel(Text(t.question, style: bodyStyle)),
        gap,
        if (t.id == 'T4' || t.id == 'T5') ...[
          for (final entry in run.journal.entries.where(
            (e) => t.id == 'T4' ? ['T2', 'T3'].contains(e.key) : e.key == 'T4',
          ))
            Text(entry.value, style: small),
          gap,
        ],
        if (t.kind == AnswerKind.choice)
          for (final option in t.options)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  backgroundColor: input.text == option ? gold : Colors.white,
                  foregroundColor: ink,
                ),
                onPressed: () => setState(() {
                  input.text = option;
                  feedback = null;
                }),
                child: Text(option, textAlign: TextAlign.center),
              ),
            )
        else
          TextField(
            controller: input,
            onSubmitted: (_) => submit(t),
            keyboardType: t.kind == AnswerKind.number
                ? TextInputType.number
                : TextInputType.text,
            decoration: const InputDecoration(labelText: 'Cevabın'),
          ),
        if (feedback != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                feedback!,
                style: const TextStyle(color: Color(0xffa3311d)),
              ),
            ),
          ),
        gap,
        FilledButton(
          onPressed: () => submit(t),
          child: const Text('Cevabı kontrol et'),
        ),
        gap,
        Text(
          '${p.wrong} yanlış   ·   ${p.used.length} ipucu kullanıldı',
          style: small,
        ),
        gap,
        for (int i = 0; i < t.hints.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: p.used.contains(i)
                ? panel(
                    Text(t.hints[i], style: bodyStyle),
                    color: const Color(0xffffeabf),
                  )
                : OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        await vm.hint(t.id, i);
                      } on GameError catch (e) {
                        problem(e);
                      }
                    },
                    icon: const Icon(Icons.lightbulb_outline),
                    label: Text('İpucu ${i + 1} aç  ·  −10 puan'),
                  ),
          ),
      ],
    ];
  }

  List<Widget> journal() => [
    const Text('İpucu günlüğü', style: heading),
    gap,
    if (run.journal.isEmpty)
      const Text(
        'Görevleri tamamladıkça bulduğun parçalar burada birikecek.',
        style: bodyStyle,
      ),
    for (final e in run.journal.entries) ...[
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${e.key}  /  ${vm.scenario.tasks[e.key]!.name}',
              style: small,
            ),
            const SizedBox(height: 8),
            Text(e.value, style: bodyStyle),
          ],
        ),
      ),
      gap,
    ],
  ];
  List<Widget> history() => [
    const Text('Oyun geçmişi', style: heading),
    gap,
    for (final game in vm.games) ...[
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${DateTime.fromMicrosecondsSinceEpoch(game.started).toString().substring(0, 16)}   ·   ${game.finished
                  ? "Bitti"
                  : game == run
                  ? "Etkin"
                  : "Yarım kaldı"}',
              style: small,
            ),
            const SizedBox(height: 8),
            Text(
              '${game.total} puan   ·   ${game.scenario.root.completed(game)}/5 görev',
              style: bodyStyle,
            ),
          ],
        ),
      ),
      gap,
    ],
  ];
}

class StationEntry extends StatefulWidget {
  const StationEntry({super.key, required this.camera});
  final bool camera;
  @override
  State<StationEntry> createState() => _StationEntryState();
}

class _StationEntryState extends State<StationEntry> {
  final input = TextEditingController();
  late bool camera = widget.camera;
  bool sent = false;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void send(String? code) {
    if (!mounted || sent || code == null || code.trim().isEmpty) return;
    sent = true;
    Navigator.pop(context, code);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(camera ? 'QR tara' : 'Kod gir')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          if (camera) ...[
            const Text('Karttaki QR kodunu kameraya göster.', style: bodyStyle),
            gap,
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 1,
                child: MobileScanner(
                  placeholderBuilder: (_) =>
                      const Center(child: CircularProgressIndicator()),
                  errorBuilder: (_, _) => const Center(
                    child: Text(
                      'Kamera açılamadı. Kamera iznini kontrol et veya karttaki kodu elle gir.',
                      style: bodyStyle,
                    ),
                  ),
                  onDetect: (capture) {
                    if (!camera) return;
                    for (final item in capture.barcodes) {
                      if (item.format == BarcodeFormat.qrCode) {
                        send(item.rawValue);
                      }
                    }
                  },
                ),
              ),
            ),
            gap,
            FilledButton(
              onPressed: () => setState(() => camera = false),
              child: const Text('Kod gir'),
            ),
          ] else ...[
            const Text(
              'QR kartının altında yazan istasyon kodunu gir.',
              style: bodyStyle,
            ),
            gap,
            TextField(
              controller: input,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              onSubmitted: send,
              decoration: const InputDecoration(labelText: 'İstasyon kodu'),
            ),
            gap,
            FilledButton(
              onPressed: () => send(input.text),
              child: const Text('İstasyona git'),
            ),
          ],
        ],
      ),
    ),
  );
}
