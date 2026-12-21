import 'package:flutter/material.dart';
import 'route_guide.dart';
import 'station_entry.dart';
export 'station_entry.dart';
import 'game.dart';
import 'storage.dart';
import 'campus_art.dart';

const gap = SizedBox(height: 16);
const heading = TextStyle(
  color: ink,
  fontSize: 30,
  height: 1.15,
  fontWeight: FontWeight.w800,
  letterSpacing: -0.8,
);
const bodyStyle = TextStyle(color: ink, fontSize: 16, height: 1.45);
const small = TextStyle(color: teal, fontWeight: FontWeight.w700, fontSize: 14);

Widget panel(Widget child, {Color color = Colors.white}) => Container(
  width: double.infinity,
  padding: const EdgeInsets.all(18),
  decoration: BoxDecoration(
    color: color,
    border: color == Colors.white
        ? Border.all(color: const Color(0xffe2e6de))
        : null,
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
  final hiddenHints = <int>{};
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
      hiddenHints.clear();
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
    final selectedScenario = await showModalBottomSheet<Scenario>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Senaryo seç', style: heading),
              gap,
              Material(
                color: fog,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.pop(ctx, vm.scenario),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.folder_open_rounded,
                          color: teal,
                          size: 32,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                vm.scenario.root.name,
                                style: bodyStyle.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${vm.scenario.root.count} istasyon  ·  Çevrimdışı',
                                style: small,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_rounded, color: ink),
                      ],
                    ),
                  ),
                ),
              ),
              gap,
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Vazgeç'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selectedScenario == null) return;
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
      await vm.start(selectedScenario);
      if (mounted) show(PageMode.map);
    } on GameError catch (e) {
      problem(e);
    }
  }

  Future<void> station(bool camera) async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => StationEntry(camera: camera, activate: vm.scan),
      ),
    );
    if (!mounted || code == null) return;
    selected = vm.scenario.station(code);
    show(PageMode.task);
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
            : 'Yanlış cevap. Tekrar deneyebilirsin.',
      );
    } on GameError catch (e) {
      problem(e);
    }
  }

  void back() => show(page == PageMode.task ? PageMode.map : PageMode.home);

  void rules() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Nasıl oynanır?', style: heading),
            gap,
            const Text(
              '1. Araştırma Ofisi kartını tara. Kameran yoksa kartın altındaki kodu gir.',
              style: bodyStyle,
            ),
            gap,
            const Text(
              '2. Bulmacayı çöz. Görevi tamamlayınca bulduğun parçalar günlüğe eklenir.',
              style: bodyStyle,
            ),
            gap,
            const Text(
              '3. Kütüphane ve Laboratuvarı istediğin sırada ziyaret et. İki parçayı birleştirip arşive ulaş.',
              style: bodyStyle,
            ),
            gap,
            panel(
              const Text(
                'Her görev 100 puan. Her yeni ipucu 10 puan, her yanlış cevap 5 puan düşürür. Günlük ücretsizdir.',
                style: bodyStyle,
              ),
              color: fog,
            ),
            gap,
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Anladım'),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final tab = [
      PageMode.map,
      PageMode.journal,
      PageMode.history,
    ].indexOf(page);
    final isHome = page == PageMode.home;
    return PopScope(
      canPop: isHome,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back();
      },
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 68,
          leadingWidth: 60,
          leading: isHome
              ? const Icon(Icons.explore_rounded, size: 34, color: teal)
              : BackButton(onPressed: back),
          titleSpacing: 0,
          title: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Kampüs Avı',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: -.7,
              ),
            ),
          ),
          actions: [
            if (vm.current != null && !isHome)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xffffebbf),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.stars_rounded, size: 18, color: rust),
                    const SizedBox(width: 5),
                    Text(
                      '${run.total} puan',
                      style: small.copyWith(color: ink, fontSize: 13),
                    ),
                  ],
                ),
              ),
            IconButton(
              tooltip: 'Nasıl oynanır?',
              onPressed: rules,
              icon: const Icon(Icons.help_outline_rounded),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                key: ValueKey((
                  page,
                  vm.current?.started,
                  selected?.id,
                  selected == null ? null : vm.current?.at(selected!.id).done,
                )),
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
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
                selectedIndex: tab,
                height: 72,
                onDestinationSelected: (i) =>
                    show([PageMode.map, PageMode.journal, PageMode.history][i]),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.route_outlined),
                    selectedIcon: Icon(Icons.route),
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
      borderRadius: BorderRadius.circular(26),
      child: const AspectRatio(
        aspectRatio: 380 / 286,
        child: CustomPaint(painter: CampusArt()),
      ),
    ),
    const SizedBox(height: 24),
    Row(
      children: [
        Container(width: 28, height: 3, color: rust),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'KAMPÜS GİZEMİ   /   01',
            style: small.copyWith(
              color: rust,
              letterSpacing: 1.4,
              fontSize: 12,
            ),
          ),
        ),
      ],
    ),
    const SizedBox(height: 9),
    Text(
      vm.scenario.root.name,
      style: heading.copyWith(fontSize: 42, letterSpacing: -1.7, height: 1.08),
    ),
    const SizedBox(height: 10),
    const Text(
      'Bir araştırma dosyası kayıp. Kampüse gizlenen iki parçayı bul ve arşivin kilidini aç.',
      style: bodyStyle,
    ),
    const SizedBox(height: 20),
    if (vm.current == null) ...[
      const Wrap(
        spacing: 20,
        runSpacing: 8,
        children: [
          Info(icon: Icons.pin_drop_outlined, label: '5 istasyon'),
          Info(icon: Icons.star_border_rounded, label: '500 puan'),
          Info(icon: Icons.wifi_off, label: 'Çevrimdışı'),
        ],
      ),
      const SizedBox(height: 26),
    ] else ...[
      progress(compact: true),
      gap,
      FilledButton.icon(
        onPressed: () => show(PageMode.map),
        icon: const Icon(Icons.arrow_forward_rounded),
        iconAlignment: IconAlignment.end,
        label: Text(run.finished ? 'Sonuçları gör' : 'Devam et'),
      ),
      const SizedBox(height: 10),
    ],
    if (vm.current == null)
      FilledButton.icon(
        onPressed: start,
        iconAlignment: IconAlignment.end,
        icon: const Icon(Icons.arrow_forward_rounded),
        label: const Text('Yeni oyun'),
      )
    else
      OutlinedButton(onPressed: start, child: const Text('Yeni oyun')),
    if (vm.current == null)
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: TextButton.icon(
          onPressed: rules,
          icon: const Icon(Icons.menu_book_outlined, size: 19),
          label: const Text('Oyun kuralları'),
        ),
      ),
  ];

  Widget progress({bool compact = false}) {
    final root = vm.scenario.root;
    final n = root.completed(run);
    final color = compact ? ink : Colors.white;
    return panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!compact) ...[
            Text(
              run.finished ? 'Dosyayı buldun!' : 'Görev rotası',
              style: heading.copyWith(color: color, fontSize: 25),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            run.finished
                ? '${run.total} / 500 puan'
                : '$n / ${root.count} görev tamamlandı${compact ? "  ·  ${run.total} puan" : ""}',
            style: bodyStyle.copyWith(color: color, fontSize: 15),
          ),
          const SizedBox(height: 12),
          Semantics(
            label: '${root.count} görevden $n tanesi tamamlandı',
            child: Row(
              children: [
                for (int i = 0; i < root.count; i++)
                  Expanded(
                    child: Container(
                      height: 7,
                      margin: EdgeInsets.only(
                        right: i == root.count - 1 ? 0 : 5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: i < n
                            ? (compact ? teal : gold)
                            : (compact
                                  ? const Color(0xffaec9be)
                                  : const Color(0xff466366)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      color: compact ? fog : ink,
    );
  }

  List<Widget> route() => [
    progress(),
    gap,
    if (!run.finished)
      LayoutBuilder(
        builder: (context, box) {
          final vertical =
              MediaQuery.textScalerOf(context).scale(16) > 21 ||
              box.maxWidth < 290;
          final buttons = [
            FilledButton.icon(
              onPressed: () => station(true),
              style: FilledButton.styleFrom(backgroundColor: teal),
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('QR tara'),
            ),
            FilledButton.icon(
              onPressed: () => station(false),
              style: FilledButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: ink,
              ),
              icon: const Icon(Icons.keyboard_outlined),
              label: const Text('Kod gir'),
            ),
          ];
          return vertical
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    buttons.first,
                    const SizedBox(height: 8),
                    buttons.last,
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: buttons.first),
                    const SizedBox(width: 10),
                    Expanded(child: buttons.last),
                  ],
                );
        },
      )
    else ...[
      panel(
        Column(
          children: [
            const Icon(Icons.emoji_events_rounded, color: rust, size: 40),
            const SizedBox(height: 8),
            Text(
              '${run.values.values.fold<int>(0, (a, p) => a + p.wrong)} yanlış  ·  ${run.values.values.fold<int>(0, (a, p) => a + p.used.length)} ipucu',
              style: bodyStyle,
            ),
          ],
        ),
      ),
      gap,
      FilledButton(onPressed: start, child: const Text('Yeni oyun')),
    ],
    if (vm.hasChoice) ...[gap, recommendation()],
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

  Widget recommendation() {
    final task = vm.suggestion!;
    final short = vm.preference is ShortWalk;
    return panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              'Öneri · ${task.name}',
              style: bodyStyle.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            short
                ? 'Ofisten yaklaşık ${task.walkMinutes} dk. Süreler senaryoya aittir.'
                : 'Daha kolay bulmacayla başla. İki sıra da geçerli.',
            style: bodyStyle.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final pair in const [
                ('Kısa yürüyüş', ShortWalk()),
                ('Kolay bulmaca', EasyPuzzle()),
              ])
                ChoiceChip(
                  label: Text(pair.$1),
                  selected: vm.preference == pair.$2,
                  selectedColor: gold,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  side: BorderSide.none,
                  labelStyle: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (_) => setState(() => vm.preference = pair.$2),
                ),
            ],
          ),
        ],
      ),
      color: fog,
    );
  }

  Widget tile(Task t) {
    final s = run.state(t.id);
    final locked = s is Locked;
    final desc = switch (s) {
      Locked(:final requires) => 'Kilitli  ·  Önce ${requires.join(" ve ")}',
      Completed() => 'Tamamlandı  ·  ${run.at(t.id).points} puan',
      Ready() => 'Hazır  ·  Kartı tara',
      Playing() => 'Devam ediyor',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: locked ? const Color(0xffedece6) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: locked
              ? null
              : () {
                  if (s is Ready) {
                    station(true);
                    return;
                  }
                  selected = t;
                  show(PageMode.task);
                },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: locked ? Colors.white : fog,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    stationIcon(t.id),
                    color: locked ? const Color(0xff576561) : teal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${t.id}  ·  ${t.name}',
                        style: bodyStyle.copyWith(
                          fontWeight: FontWeight.bold,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        desc,
                        style: small.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                          color: locked ? const Color(0xff495956) : teal,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  locked
                      ? Icons.lock_outline
                      : s is Completed
                      ? Icons.check_circle
                      : Icons.chevron_right,
                  color: locked ? const Color(0xff576561) : teal,
                  size: 21,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> detail(Task t) {
    final p = run.at(t.id);
    return [
      Info(icon: stationIcon(t.id), label: 'İstasyon  ·  ${t.id}'),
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
              Text('Doğru cevap · ${p.answer}', style: small),
              gap,
              Text(run.journal[t.id]!, style: bodyStyle),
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
        panel(Text(t.question, style: bodyStyle.copyWith(fontSize: 17))),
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
              child: Semantics(
                selected: input.text == option,
                child: OutlinedButton.icon(
                  icon: Icon(
                    input.text == option
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                    backgroundColor: input.text == option ? fog : Colors.white,
                    foregroundColor: ink,
                  ),
                  onPressed: () => setState(() {
                    input.text = option;
                    feedback = null;
                  }),
                  label: Text(option, textAlign: TextAlign.center),
                ),
              ),
            )
        else
          TextField(
            controller: input,
            onChanged: (_) {
              if (feedback != null) setState(() => feedback = null);
            },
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
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!hiddenHints.contains(i))
                        panel(
                          Text(t.hints[i], style: bodyStyle),
                          color: const Color(0xffffeabf),
                        ),
                      TextButton.icon(
                        icon: Icon(
                          hiddenHints.contains(i)
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        label: Text(
                          hiddenHints.contains(i)
                              ? 'İpucu ${i + 1} · Göster (ücretsiz)'
                              : 'İpucu ${i + 1} · Gizle',
                        ),
                        onPressed: () => setState(() {
                          if (!hiddenHints.add(i)) hiddenHints.remove(i);
                        }),
                      ),
                    ],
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
      panel(
        const Column(
          children: [
            Icon(Icons.auto_stories_outlined, color: teal, size: 52),
            gap,
            Text('Henüz bir ipucu yok', style: small),
            gap,
            Text(
              'Her görevin sonunda bulduğun parça buraya kaydedilir. İlk notu almak için Araştırma Ofisi’ne git.',
              style: bodyStyle,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    for (final e in run.journal.entries) ...[
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Info(
              icon: stationIcon(e.key),
              label: '${e.key}  /  ${vm.scenario.tasks[e.key]!.name}',
            ),
            const SizedBox(height: 8),
            SelectableText(
              e.value,
              style: bodyStyle.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      gap,
    ],
  ];
  List<Widget> history() => [
    const Text('Oyun geçmişi', style: heading),
    gap,
    if (vm.games.any((g) => g.finished)) ...[
      panel(
        Text(
          'En iyi sonuç  ·  ${vm.games.where((g) => g.finished).map((g) => g.total).reduce((a, b) => a > b ? a : b)} puan',
          style: bodyStyle.copyWith(fontWeight: FontWeight.bold),
        ),
        color: fog,
      ),
      gap,
    ],
    for (final game in vm.games) ...[
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${localTime(game.started)}   ·   ${game.finished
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

String localTime(int value) {
  final d = DateTime.fromMicrosecondsSinceEpoch(value);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}.${two(d.month)}.${d.year}  ${two(d.hour)}:${two(d.minute)}';
}

IconData stationIcon(String id) => switch (id) {
  'T1' => Icons.business_center_outlined,
  'T2' => Icons.local_library_outlined,
  'T3' => Icons.science_outlined,
  'T4' => Icons.groups_outlined,
  _ => Icons.inventory_2_outlined,
};

class Info extends StatelessWidget {
  const Info({super.key, required this.label, required this.icon});
  final String label;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: teal, size: 20),
      const SizedBox(width: 6),
      Flexible(child: Text(label, style: small.copyWith(fontSize: 13))),
    ],
  );
}
