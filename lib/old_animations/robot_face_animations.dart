import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const FluxCoreApp());

// ==========================================
// 1. CONTROLLER & ENUMS
// ==========================================

enum CoreState {
  neutral,
  happy,
  angry,
  sad,
  scared,
  sleeping,
  lookLeft,
  lookRight,
  lookUp,
  lookDown,
  lookAround,
  greetingHi,
  greetingHello,
  thinking,
  connecting,
  connected,
  listening,
}

class FluxController {
  final _stateController = StreamController<CoreState>.broadcast();
  Stream<CoreState> get stateStream => _stateController.stream;
  CoreState _current = CoreState.neutral;
  CoreState get current => _current;

  void setState(CoreState state) {
    _current = state;
    _stateController.add(state);
  }

  void dispose() => _stateController.close();
}

// ==========================================
// 2. MAIN APP
// ==========================================

class FluxCoreApp extends StatelessWidget {
  const FluxCoreApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black),
      home: const FluxScreen(),
    );
  }
}

class FluxScreen extends StatefulWidget {
  const FluxScreen({super.key});
  @override
  State<FluxScreen> createState() => _FluxScreenState();
}

class _FluxScreenState extends State<FluxScreen> {
  final FluxController _controller = FluxController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          FluxRobotEyes(controller: _controller),
          _buildControls(),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Positioned(
      bottom: 20,
      left: 0,
      right: 0,
      child: Container(
        height: 100,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black, Colors.transparent],
          ),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: CoreState.values
                .map(
                  (state) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(
                        state.name.toUpperCase(),
                        style: const TextStyle(fontSize: 10),
                      ),
                      backgroundColor: _controller.current == state
                          ? Colors.cyanAccent
                          : Colors.grey[900],
                      labelStyle: TextStyle(
                        color: _controller.current == state
                            ? Colors.black
                            : Colors.white,
                      ),
                      onPressed: () =>
                          setState(() => _controller.setState(state)),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 3. THE ROBOT EYES WIDGET
// ==========================================

class FluxRobotEyes extends StatefulWidget {
  final FluxController controller;
  const FluxRobotEyes({super.key, required this.controller});
  @override
  State<FluxRobotEyes> createState() => _FluxRobotEyesState();
}

class _FluxRobotEyesState extends State<FluxRobotEyes>
    with TickerProviderStateMixin {
  CoreState _state = CoreState.neutral;
  late AnimationController _pulseCtrl,
      _blinkCtrl,
      _lookCtrl,
      _waveCtrl,
      _hiCtrl,
      _spinCtrl,
      _thinkingCtrl;
  Alignment _eyeAlignment = Alignment.center;
  late Animation<Alignment> _lookAnim;
  Timer? _blinkTimer, _wanderTimer;
  int _thinkingMode = 0;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _lookCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat();
    _hiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _thinkingCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _lookAnim = AlignmentTween(
      begin: Alignment.center,
      end: Alignment.center,
    ).animate(_lookCtrl);

    _startBlinking();
    widget.controller.stateStream.listen((s) {
      if (!mounted) return;
      setState(() {
        _state = s;
        if (s == CoreState.thinking) _thinkingMode = (_thinkingMode + 1) % 3;
        if (s == CoreState.greetingHi || s == CoreState.greetingHello)
          _hiCtrl.forward(from: 0);
      });
      _manageMovement(s);
    });
  }

  void _startBlinking() {
    _blinkTimer = Timer.periodic(
      Duration(milliseconds: 2000 + Random().nextInt(2000)),
      (_) {
        if (_state != CoreState.sleeping && _state != CoreState.thinking) {
          _blinkCtrl.forward().then((_) => _blinkCtrl.reverse());
        }
      },
    );
  }

  void _manageMovement(CoreState s) {
    _wanderTimer?.cancel();
    if (s == CoreState.sad) {
      _startSadShifty();
    } else if (s.name.contains('look') || s == CoreState.lookAround) {
      _startWander(s);
    } else {
      _animateEyes(Alignment.center);
    }
  }

  void _startSadShifty() {
    _wanderTimer = Timer.periodic(const Duration(milliseconds: 1000), (_) {
      _animateEyes(Alignment(Random().nextDouble() * 0.4 - 0.2, 0.4));
    });
  }

  void _startWander(CoreState dir) {
    _wanderTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      double x = 0, y = 0;
      final r = Random();
      switch (dir) {
        case CoreState.lookLeft:
          x = -0.7;
          break;
        case CoreState.lookRight:
          x = 0.7;
          break;
        case CoreState.lookUp:
          y = -0.7;
          break;
        case CoreState.lookDown:
          y = 0.7;
          break;
        case CoreState.lookAround:
          x = r.nextDouble() * 1.4 - 0.7;
          y = r.nextDouble() * 1.4 - 0.7;
          break;
        default:
          break;
      }
      _animateEyes(Alignment(x, y));
    });
  }

  void _animateEyes(Alignment target) {
    _lookAnim = AlignmentTween(
      begin: _eyeAlignment,
      end: target,
    ).animate(CurvedAnimation(parent: _lookCtrl, curve: Curves.easeInOut));
    _lookCtrl.forward(from: 0).then((_) => _eyeAlignment = target);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _blinkCtrl.dispose();
    _lookCtrl.dispose();
    _waveCtrl.dispose();
    _hiCtrl.dispose();
    _spinCtrl.dispose();
    _thinkingCtrl.dispose();
    _blinkTimer?.cancel();
    _wanderTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _pulseCtrl,
        _blinkCtrl,
        _lookCtrl,
        _waveCtrl,
        _hiCtrl,
        _spinCtrl,
        _thinkingCtrl,
      ]),
      builder: (context, _) {
        final look = _getLook();
        double blink = 1.0 - _blinkCtrl.value;
        if (_state == CoreState.sleeping) blink = 0.1;

        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // 1. GREETING TEXT
            if (_state == CoreState.greetingHi ||
                _state == CoreState.greetingHello)
              _buildGreetingText(),

            // 2. SLEEPING PARTICLES (Moved inside the Stack with a safe offset)
            if (_state == CoreState.sleeping)
              Transform(
                transform: Matrix4.translationValues(80, -60, 0),
                child: ZzzParticles(),
              ),

            // 3. EYES
            Transform.translate(
              offset: _getShakeOffset(look),
              child: Align(
                alignment: _lookAnim.value,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildEye(look, isLeft: true, blink: blink),
                    SizedBox(width: look.eyeGap),
                    _buildEye(look, isLeft: false, blink: blink),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGreetingText() {
    double floatUp = _hiCtrl.value * 120;
    double opacity = (1.0 - _hiCtrl.value).clamp(0.0, 1.0);
    return Transform.translate(
      offset: Offset(0, -80 - floatUp),
      child: Opacity(
        opacity: opacity,
        child: Text(
          _state == CoreState.greetingHi ? "HI!" : "HELLO!",
          style: const TextStyle(
            color: Colors.cyanAccent,
            fontSize: 50,
            fontWeight: FontWeight.bold,
            letterSpacing: 5,
          ),
        ),
      ),
    );
  }

  Offset _getShakeOffset(EyeLook look) {
    if (look.shake == 0) return Offset.zero;
    return Offset(
      (Random().nextDouble() - 0.5) * look.shake,
      (Random().nextDouble() - 0.5) * look.shake,
    );
  }

  Widget _buildEye(
    EyeLook look, {
    required bool isLeft,
    required double blink,
  }) {
    if (_state == CoreState.listening) return _buildWaveform(look.color);
    if (_state == CoreState.thinking)
      return _buildThinkingAnimation(look.color);

    double rot = isLeft ? look.rotation : -look.rotation;

    return Transform.rotate(
      angle: rot,
      child: Container(
        width: look.w,
        height: look.h * blink,
        decoration: BoxDecoration(
          color: look.color,
          borderRadius: BorderRadius.circular(look.radius),
          boxShadow: [
            BoxShadow(
              color: look.color.withOpacity(0.5),
              blurRadius: 20,
              spreadRadius: 2,
            ),
            const BoxShadow(
              color: Colors.white,
              blurRadius: 2,
              spreadRadius: -2,
            ),
          ],
        ),
        child: Center(
          child: _state == CoreState.connecting
              ? RotationTransition(
                  turns: _spinCtrl,
                  child: const Icon(Icons.sync, color: Colors.black, size: 22),
                )
              : _state == CoreState.connected
              ? const Icon(Icons.check, color: Colors.black, size: 26)
              : null,
        ),
      ),
    );
  }

  Widget _buildThinkingAnimation(Color color) {
    switch (_thinkingMode) {
      case 0:
        return _thinkingNeuralPulse(color);
      case 1:
        return _thinkingDataMatrix(color);
      case 2:
        return _thinkingOrbital(color);
      default:
        return _thinkingNeuralPulse(color);
    }
  }

  Widget _thinkingNeuralPulse(Color color) {
    return Stack(
      alignment: Alignment.center,
      children: [
        ...List.generate(3, (i) {
          double p = (_thinkingCtrl.value + (i * 0.33)) % 1.0;
          return Opacity(
            opacity: 1.0 - p,
            child: Container(
              width: p * 70,
              height: p * 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
              ),
            ),
          );
        }),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ],
    );
  }

  Widget _thinkingDataMatrix(Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (i) {
        double op = ((_thinkingCtrl.value + (i * 0.25)) % 1.0);
        return Opacity(
          opacity: op,
          child: Container(
            width: 30,
            height: 5,
            margin: const EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }

  Widget _thinkingOrbital(Color color) {
    return RotationTransition(
      turns: _spinCtrl,
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 30),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveform(Color color) {
    return Row(
      children: List.generate(5, (i) {
        double h =
            15 + (sin((_waveCtrl.value * 2 * pi) + (i * 0.8)) * 25).abs();
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2.5),
          width: 6,
          height: h,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }

  EyeLook _getLook() {
    bool isLooking = _state.name.contains('look');
    double gap = isLooking ? 10.0 : 20.0; // VERY TIGHT GAP

    switch (_state) {
      case CoreState.angry:
        // Wide (110) and very thin (12)
        return EyeLook(
          color: Colors.redAccent,
          w: 110,
          h: 12,
          rotation: 0.5,
          radius: 2,
          shake: 4,
          eyeGap: 10,
        );
      case CoreState.sad:
        return EyeLook(
          color: Colors.blueAccent,
          w: 35,
          h: 45,
          radius: 20,
          eyeGap: gap,
        );
      case CoreState.scared:
        return EyeLook(
          color: Colors.deepPurpleAccent,
          w: 50,
          h: 50,
          shake: 5,
          eyeGap: gap,
        );
      case CoreState.happy:
        return EyeLook(
          color: Colors.amberAccent,
          w: 45,
          h: 65,
          radius: 30,
          eyeGap: gap,
        );
      case CoreState.thinking:
        return EyeLook(color: Colors.purpleAccent, eyeGap: 40);
      default:
        return EyeLook(color: Colors.cyanAccent, eyeGap: gap);
    }
  }
}

class EyeLook {
  final Color color;
  final double w, h, rotation, radius, shake, eyeGap;
  EyeLook({
    required this.color,
    this.w = 45,
    this.h = 55,
    this.rotation = 0,
    this.radius = 12,
    this.shake = 0,
    this.eyeGap = 20,
  });
}

// ==========================================
// ZZZ ANIMATION COMPONENT
// ==========================================
class ZzzParticles extends StatefulWidget {
  const ZzzParticles({super.key});
  @override
  State<ZzzParticles> createState() => _ZzzParticlesState();
}

class _ZzzParticlesState extends State<ZzzParticles>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        // We generate 3 "Z"s that follow each other
        return Stack(
          children: List.generate(3, (i) {
            double p = (_c.value + (i * 0.33)) % 1.0;
            return Opacity(
              opacity: (1.0 - p).clamp(0, 1),
              child: Transform.translate(
                offset: Offset(p * 50, -p * 80),
                child: Text(
                  "Z",
                  style: TextStyle(
                    fontSize: 24 + (p * 20), // Grows as it rises
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: const [
                      Shadow(color: Colors.blueAccent, blurRadius: 10),
                    ],
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
