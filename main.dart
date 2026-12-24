import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const DiegosCoinFlipApp());

class DiegosCoinFlipApp extends StatelessWidget {
  const DiegosCoinFlipApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Diegos Coin Flip",
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const CoinHomePage(),
    );
  }
}

class CoinHomePage extends StatefulWidget {
  const CoinHomePage({super.key});

  @override
  State<CoinHomePage> createState() => _CoinHomePageState();
}

class _CoinHomePageState extends State<CoinHomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _busy = false;
  bool _heads = true;
  int _total = 0, _headCount = 0, _tailCount = 0;
  final List<String> _history = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            _busy = false;
            _total++;
            if (_heads) {
              _headCount++;
            } else {
              _tailCount++;
            }
            _history.insert(0, _heads ? 'KOPF' : 'ZAHL');
            if (_history.length > 10) _history.removeLast();
          });
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    if (_busy) return;
    setState(() {
      _busy = true;
      _heads = math.Random.secure().nextBool();
    });
    _controller.forward(from: 0);
  }

  void _reset() {
    if (_busy) return;
    setState(() {
      _total = _headCount = _tailCount = 0;
      _history.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.5),
            radius: 1.2,
            colors: [Color(0xFF49330E), Color(0xFF1B1509), Color(0xFF080808)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 46),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    const Text('✦ DIEGOS ✦',
                      style: TextStyle(color: Color(0xFFF5D77F), letterSpacing: 5, fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 5),
                    const Text('COIN FLIP',
                      style: TextStyle(color: Color(0xFFFFE6A0), letterSpacing: 5, fontSize: 25, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('GOLD EDITION',
                      style: TextStyle(color: Color(0xFFBFA66A), letterSpacing: 3, fontSize: 10)),
                    SizedBox(
                      height: 290,
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) {
                          final t = Curves.easeInOutCubic.transform(_controller.value);
                          final arc = 4 * 180 * t * (1 - t);
                          final settle = t > .88 ? math.sin((t - .88) / .12 * math.pi) * 7 : 0.0;
                          final turns = _heads ? 7 : 7.5;
                          final angle = turns * 2 * math.pi * t;
                          final tilt = math.sin(t * math.pi * 12) * (1 - t) * .12;
                          final scale = 1 + math.sin(t * math.pi) * .12;
                          final matrix = Matrix4.identity()
                            ..setEntry(3, 2, 0.0015)
                            ..translate(0.0, -arc - settle)
                            ..scale(scale)
                            ..rotateX(angle + tilt)
                            ..rotateZ(math.sin(t * math.pi * 8) * (1 - t) * .08);
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                bottom: 38,
                                child: Transform.scale(
                                  scale: 0.65 + t * .55,
                                  child: Container(
                                    width: 170, height: 25,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(100),
                                      gradient: RadialGradient(colors: [Colors.black.withOpacity(.8), Colors.transparent]),
                                    ),
                                  ),
                                ),
                              ),
                              Transform(
                                alignment: Alignment.center,
                                transform: matrix,
                                child: _GoldCoin(heads: !_busy ? _heads : true),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    Text(_busy ? '…' : (_total == 0 ? 'BEREIT?' : (_heads ? 'KOPF' : 'ZAHL')),
                      style: const TextStyle(fontFamily: 'Georgia', fontSize: 34, color: Color(0xFFF5D477))),
                    const SizedBox(height: 7),
                    Text(_busy ? 'Die Münze fliegt …' : (_total == 0 ? 'Ein Wurf. Eine Entscheidung.' : 'Die Münze ist gelandet.'),
                      style: const TextStyle(color: Color(0xFFC3B58F), fontSize: 12)),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _busy ? null : _flip,
                        style: ElevatedButton.styleFrom(
                          foregroundColor: const Color(0xFF281900),
                          backgroundColor: const Color(0xFFE7B94F),
                          disabledBackgroundColor: const Color(0xFF8C702F),
                          padding: const EdgeInsets.symmetric(vertical: 17),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('🪙  MÜNZE WERFEN', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(children: [
                      _StatBox(label: 'WÜRFE', value: _total),
                      const SizedBox(width: 8),
                      _StatBox(label: 'KOPF', value: _headCount),
                      const SizedBox(width: 8),
                      _StatBox(label: 'ZAHL', value: _tailCount),
                    ]),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(.045), border: Border.all(color: const Color(0x558E702F)), borderRadius: BorderRadius.circular(13)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          const Text('LETZTE WÜRFE', style: TextStyle(color: Color(0xFFF0D18A), letterSpacing: 2, fontSize: 11)),
                          TextButton(onPressed: _reset, child: const Text('Zurücksetzen', style: TextStyle(color: Color(0xFFD8C28D), fontSize: 11))),
                        ]),
                        Wrap(spacing: 7, runSpacing: 7, children: _history.isEmpty
                          ? [const Text('Noch keine Würfe', style: TextStyle(color: Colors.white38, fontSize: 12))]
                          : _history.map((v) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(border: Border.all(color: const Color(0xFFB88A30)), borderRadius: BorderRadius.circular(20)),
                              child: Text(v, style: const TextStyle(color: Color(0xFFF3D37E), fontSize: 11)),
                            )).toList()),
                      ]),
                    ),
                    const Spacer(),
                    const SizedBox(height: 22),
                    const Text('DIEGOS COIN FLIP · MAKE YOUR CHOICE',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0x66FFE6A0), fontSize: 9, letterSpacing: 2)),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _GoldCoin extends StatelessWidget {
  final bool heads;
  const _GoldCoin({required this.heads});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 142, height: 142,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFFFFF1B5), Color(0xFFE6B33D), Color(0xFF9A6410), Color(0xFFF5D16B)]),
              border: Border.all(color: const Color(0xFFFFE8A0), width: 5),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(.55), blurRadius: 22, offset: const Offset(0, 12)), const BoxShadow(color: Color(0x66FFD76A), blurRadius: 12)],
            ),
          ),
          Container(
            width: 112, height: 112,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF9A671B), width: 2)),
          ),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text(heads ? 'K' : 'Z', style: const TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.w900, fontSize: 39, color: Color(0xFF704609), shadows: [Shadow(color: Color(0xFFFFE9A3), offset: Offset(0, 1))])),
            Text(heads ? 'KOPF' : 'ZAHL', style: const TextStyle(fontSize: 9, letterSpacing: 2, fontWeight: FontWeight.bold, color: Color(0xFF704609))),
          ]),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final int value;
  const _StatBox({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: Colors.white.withOpacity(.045), border: Border.all(color: const Color(0x558E702F)), borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        Text('$value', style: const TextStyle(color: Color(0xFFF4D276), fontSize: 21, fontWeight: FontWeight.bold)),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(color: Color(0xFFC7B98F), fontSize: 9, letterSpacing: 1)),
      ]),
    ),
  );
}
