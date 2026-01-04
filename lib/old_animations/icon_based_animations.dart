import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const FluxCoreApp());
}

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
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: FluxCoreWidget(controller: _controller)),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 140,
              padding: const EdgeInsets.symmetric(vertical: 10),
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
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 3. THE FLUX CORE WIDGET
// ==========================================

class FluxCoreWidget extends StatefulWidget {
  final FluxController controller;
  const FluxCoreWidget({super.key, required this.controller});

  @override
  State<FluxCoreWidget> createState() => _FluxCoreWidgetState();
}

class _FluxCoreWidgetState extends State<FluxCoreWidget>
    with TickerProviderStateMixin {
  CoreState _state = CoreState.neutral;

  late AnimationController _pulseCtrl,
      _spinCtrl,
      _shakeCtrl,
      _bounceCtrl,
      _hiCtrl,
      _lookCtrl;
  late Animation<Alignment> _lookAnimation;
  Timer? _wanderTimer;
  Alignment _currentAlignment = Alignment.center;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    )..repeat(reverse: true);
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..repeat(reverse: true);
    _hiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _lookCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _lookAnimation = AlignmentTween(
      begin: Alignment.center,
      end: Alignment.center,
    ).animate(CurvedAnimation(parent: _lookCtrl, curve: Curves.easeInOutCubic));

    widget.controller.stateStream.listen((newState) {
      if (mounted) {
        setState(() {
          _state = newState;
          if (_state == CoreState.greetingHi ||
              _state == CoreState.greetingHello) {
            _hiCtrl.forward(from: 0);
          }
          _manageWander(newState);
        });
      }
    });
  }

  void _manageWander(CoreState s) {
    _wanderTimer?.cancel();
    // Only look directions and look around use the wander timer
    if ([
      CoreState.lookLeft,
      CoreState.lookRight,
      CoreState.lookUp,
      CoreState.lookDown,
      CoreState.lookAround,
    ].contains(s)) {
      _startWander(s);
    } else {
      _animateToAlignment(Alignment.center);
    }
  }

  void _startWander(CoreState direction) {
    _wanderTimer = Timer.periodic(const Duration(milliseconds: 800), (t) {
      if (!mounted) return;
      final r = Random();
      Alignment target;

      switch (direction) {
        case CoreState.lookLeft:
          target = Alignment(
            -0.8 + (r.nextDouble() * 0.3),
            (r.nextDouble() * 0.8) - 0.4,
          );
          break;
        case CoreState.lookRight:
          target = Alignment(
            0.8 - (r.nextDouble() * 0.3),
            (r.nextDouble() * 0.8) - 0.4,
          );
          break;
        case CoreState.lookUp:
          target = Alignment(
            (r.nextDouble() * 1.0) - 0.5,
            -0.8 + (r.nextDouble() * 0.3),
          );
          break;
        case CoreState.lookDown:
          target = Alignment(
            (r.nextDouble() * 1.0) - 0.5,
            0.8 - (r.nextDouble() * 0.3),
          );
          break;
        case CoreState.lookAround:
          target = Alignment(
            (r.nextDouble() * 1.8) - 0.9,
            (r.nextDouble() * 1.8) - 0.9,
          );
          break;
        default:
          target = Alignment.center;
      }
      _animateToAlignment(target);
    });
  }

  void _animateToAlignment(Alignment target) {
    _lookAnimation = AlignmentTween(
      begin: _currentAlignment,
      end: target,
    ).animate(CurvedAnimation(parent: _lookCtrl, curve: Curves.easeInOutCubic));
    _lookCtrl.forward(from: 0).then((_) {
      if (mounted) _currentAlignment = target;
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _spinCtrl.dispose();
    _shakeCtrl.dispose();
    _bounceCtrl.dispose();
    _hiCtrl.dispose();
    _lookCtrl.dispose();
    _wanderTimer?.cancel();
    super.dispose();
  }

  CoreProps _getProps() {
    switch (_state) {
      case CoreState.happy:
        return CoreProps(color: Colors.amberAccent, size: 160, glow: 50);
      case CoreState.angry:
        return CoreProps(
          color: Colors.redAccent,
          size: 140,
          radius: 15,
          glow: 80,
          isShaking: true,
          rotation: pi / 4,
        );
      case CoreState.sad:
        return CoreProps(
          color: Colors.blueAccent,
          size: 110,
          widthF: 1.4,
          heightF: 0.8,
          radius: 40,
          glow: 20,
          isMelt: true,
        );
      case CoreState.scared:
        return CoreProps(
          color: Colors.deepPurpleAccent,
          size: 100,
          glow: 40,
          isShaking: true,
        );
      case CoreState.thinking:
        return CoreProps(
          color: Colors.purpleAccent,
          size: 130,
          radius: 40,
          glow: 50,
          showOrbit: true,
          showCloud: true,
        );
      case CoreState.listening:
        return CoreProps(
          color: Colors.cyanAccent,
          size: 80,
          widthF: 3.5,
          heightF: 0.4,
          glow: 50,
          isWave: true,
        );
      case CoreState.connecting:
        return CoreProps(
          color: Colors.orangeAccent,
          size: 110,
          glow: 40,
          showSpinner: true,
        );
      case CoreState.connected:
        return CoreProps(
          color: Colors.greenAccent,
          size: 140,
          glow: 60,
          showCheck: true,
        );
      case CoreState.sleeping:
        return CoreProps(
          color: Colors.blueGrey.withOpacity(0.2),
          size: 60,
          glow: 5,
          opacity: 0.3,
          showZzz: true,
        );
      default:
        return CoreProps(color: Colors.cyanAccent, size: 150, glow: 30);
    }
  }

  @override
  Widget build(BuildContext context) {
    final props = _getProps();
    return AnimatedBuilder(
      animation: Listenable.merge([
        _pulseCtrl,
        _shakeCtrl,
        _bounceCtrl,
        _hiCtrl,
        _spinCtrl,
        _lookCtrl,
      ]),
      builder: (context, child) {
        double w = props.size * props.widthF;
        double h = props.size * props.heightF;
        double yPos = 0;
        double rot = props.rotation;
        double scale = 1.0;

        if (_state == CoreState.neutral)
          scale = 1.0 + (_pulseCtrl.value * 0.08);
        if (props.isWave) h += (sin(_spinCtrl.value * 15) * 25).abs();

        // --- Restore Sad Melt Animation ---
        if (props.isMelt) {
          yPos = 120 + (sin(_pulseCtrl.value * pi) * 10);
          h += 20 * (1 - _pulseCtrl.value);
        }

        // --- Restore Greeting Jumps ---
        if (_state == CoreState.greetingHi ||
            _state == CoreState.greetingHello) {
          yPos -= (sin(_hiCtrl.value * pi) * 60);
        }

        if (props.isShaking) yPos += (Random().nextDouble() * 8 - 4);

        return Stack(
          alignment: Alignment.center,
          children: [
            if (props.showOrbit)
              RotationTransition(turns: _spinCtrl, child: const OrbitRing()),
            if (props.showCloud)
              const Positioned(top: 120, right: 60, child: ThinkingCloud()),
            if (props.showZzz)
              const Positioned(top: 150, right: 80, child: ZzzParticles()),
            if (_state == CoreState.greetingHi)
              FloatingText(text: "HI!", controller: _hiCtrl),
            if (_state == CoreState.greetingHello)
              FloatingText(text: "HELLO!", controller: _hiCtrl),

            Transform.translate(
              offset: Offset(
                _lookAnimation.value.x * 120,
                (_lookAnimation.value.y * 120) + yPos,
              ),
              child: Transform.rotate(
                angle: rot,
                child: Transform.scale(
                  scale: scale,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    width: w,
                    height: h,
                    decoration: BoxDecoration(
                      color: props.color.withOpacity(props.opacity),
                      borderRadius: BorderRadius.circular(props.radius),
                      boxShadow: [
                        BoxShadow(
                          color: props.color.withOpacity(0.5),
                          blurRadius: max(0, props.glow),
                          spreadRadius: max(0, props.glow / 5),
                        ),
                        const BoxShadow(
                          color: Colors.white,
                          blurRadius: 10,
                          spreadRadius: -5,
                        ),
                      ],
                    ),
                    child: Center(
                      child: props.showSpinner
                          ? RotationTransition(
                              turns: _spinCtrl,
                              child: const Icon(
                                Icons.sync,
                                size: 40,
                                color: Colors.black,
                              ),
                            )
                          : props.showCheck
                          ? const Icon(
                              Icons.check,
                              size: 50,
                              color: Colors.black,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ==========================================
// 4. COMPONENTS (STAYED THE SAME)
// ==========================================

class FloatingText extends StatelessWidget {
  final String text;
  final AnimationController controller;
  const FloatingText({super.key, required this.text, required this.controller});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        double opacity = 1.0;
        if (controller.value > 0.7) opacity = (1.0 - controller.value) / 0.3;
        return Positioned(
          top: 150 - (controller.value * 100),
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.cyanAccent,
                letterSpacing: 4,
              ),
            ),
          ),
        );
      },
    );
  }
}

class ThinkingCloud extends StatelessWidget {
  const ThinkingCloud({super.key});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            color: Colors.white24,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            color: Colors.white38,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

class OrbitRing extends StatelessWidget {
  const OrbitRing({super.key});
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: List.generate(4, (i) {
        double a = (i * 2 * pi) / 4;
        return Transform.translate(
          offset: Offset(cos(a) * 150, sin(a) * 150),
          child: Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(
              color: Colors.purpleAccent,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.purple, blurRadius: 10)],
            ),
          ),
        );
      }),
    );
  }
}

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
      builder: (context, _) => Opacity(
        opacity: (1 - _c.value).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(_c.value * 30, -_c.value * 60),
          child: const Text(
            "Zzz...",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white54,
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 5. DATA MODEL
// ==========================================

class CoreProps {
  final Color color;
  final double size, widthF, heightF, radius, glow, opacity, rotation, yOff;
  final bool isShaking,
      isWave,
      isMelt,
      showOrbit,
      showCloud,
      showZzz,
      showSpinner,
      showCheck;
  CoreProps({
    required this.color,
    required this.size,
    this.widthF = 1.0,
    this.heightF = 1.0,
    this.radius = 100,
    this.glow = 20,
    this.opacity = 1.0,
    this.rotation = 0,
    this.yOff = 0,
    this.isShaking = false,
    this.isWave = false,
    this.isMelt = false,
    this.showOrbit = false,
    this.showCloud = false,
    this.showZzz = false,
    this.showSpinner = false,
    this.showCheck = false,
  });
}
