
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

// ==========================================
// 1. ENUMS AND CONTROLLER
// ==========================================

/// The type of animation to display.
enum AnimationType {
  /// A sleek, icon-based animation.
  icon,

  /// A more expressive robot-face animation.
  robotFace,
}

/// The core emotional and action states for the animation.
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

/// Controls the state of the [FluxAnimation] widget.
class FluxController {
  final _stateController = StreamController<CoreState>.broadcast();

  /// A stream of [CoreState]s that the [FluxAnimation] widget listens to.
  Stream<CoreState> get stateStream => _stateController.stream;

  CoreState _current = CoreState.neutral;

  /// The current state of the animation.
  CoreState get current => _current;

  /// Sets the state of the animation.
  void setState(CoreState state) {
    _current = state;
    _stateController.add(state);
  }

  /// Disposes the controller.
  void dispose() => _stateController.close();
}

// ==========================================
// 2. UNIFIED FLUX ANIMATION WIDGET
// ==========================================

/// A widget that displays an animated emotional state.
class FluxAnimation extends StatelessWidget {
  /// The controller that manages the state of the animation.
  final FluxController controller;

  /// The type of animation to display.
  final AnimationType type;

  /// Creates a new [FluxAnimation] widget.
  const FluxAnimation({
    super.key,
    required this.controller,
    this.type = AnimationType.icon,
  });

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case AnimationType.icon:
        return _IconBasedAnimation(controller: controller);
      case AnimationType.robotFace:
        return _RobotFaceAnimation(controller: controller);
    }
  }
}

// ==========================================
// 3. ICON-BASED ANIMATION IMPLEMENTATION
// (Formerly FluxCoreWidget)
// ==========================================

class _IconBasedAnimation extends StatefulWidget {
  final FluxController controller;
  const _IconBasedAnimation({required this.controller});

  @override
  State<_IconBasedAnimation> createState() => _IconBasedAnimationState();
}

class _IconBasedAnimationState extends State<_IconBasedAnimation>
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

  _CoreProps _getProps() {
    switch (_state) {
      case CoreState.happy:
        return _CoreProps(color: Colors.amberAccent, size: 160, glow: 50);
      case CoreState.angry:
        return _CoreProps(
          color: Colors.redAccent,
          size: 140,
          radius: 15,
          glow: 80,
          isShaking: true,
          rotation: pi / 4,
        );
      case CoreState.sad:
        return _CoreProps(
          color: Colors.blueAccent,
          size: 110,
          widthF: 1.4,
          heightF: 0.8,
          radius: 40,
          glow: 20,
          isMelt: true,
        );
      case CoreState.scared:
        return _CoreProps(
          color: Colors.deepPurpleAccent,
          size: 100,
          glow: 40,
          isShaking: true,
        );
      case CoreState.thinking:
        return _CoreProps(
          color: Colors.purpleAccent,
          size: 130,
          radius: 40,
          glow: 50,
          showOrbit: true,
          showCloud: true,
        );
      case CoreState.listening:
        return _CoreProps(
          color: Colors.cyanAccent,
          size: 80,
          widthF: 3.5,
          heightF: 0.4,
          glow: 50,
          isWave: true,
        );
      case CoreState.connecting:
        return _CoreProps(
          color: Colors.orangeAccent,
          size: 110,
          glow: 40,
          showSpinner: true,
        );
      case CoreState.connected:
        return _CoreProps(
          color: Colors.greenAccent,
          size: 140,
          glow: 60,
          showCheck: true,
        );
      case CoreState.sleeping:
        return _CoreProps(
          color: Colors.blueGrey.withOpacity(0.2),
          size: 60,
          glow: 5,
          opacity: 0.3,
          showZzz: true,
        );
      default:
        return _CoreProps(color: Colors.cyanAccent, size: 150, glow: 30);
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

        if (_state == CoreState.neutral) {
          scale = 1.0 + (_pulseCtrl.value * 0.08);
        }
        if (props.isWave) h += (sin(_spinCtrl.value * 15) * 25).abs();

        if (props.isMelt) {
          yPos = 120 + (sin(_pulseCtrl.value * pi) * 10);
          h += 20 * (1 - _pulseCtrl.value);
        }

        if (_state == CoreState.greetingHi ||
            _state == CoreState.greetingHello) {
          yPos -= (sin(_hiCtrl.value * pi) * 60);
        }

        if (props.isShaking) yPos += (Random().nextDouble() * 8 - 4);

        return Stack(
          alignment: Alignment.center,
          children: [
            if (props.showOrbit)
              RotationTransition(turns: _spinCtrl, child: const _OrbitRing()),
            if (props.showCloud)
              const Positioned(top: 120, right: 60, child: _ThinkingCloud()),
            if (props.showZzz)
              const Positioned(top: 150, right: 80, child: _ZzzParticles()),
            if (_state == CoreState.greetingHi)
              _FloatingText(text: "HI!", controller: _hiCtrl),
            if (_state == CoreState.greetingHello)
              _FloatingText(text: "HELLO!", controller: _hiCtrl),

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
// 4. ROBOT FACE ANIMATION IMPLEMENTATION
// (Formerly FluxRobotEyes)
// ==========================================

class _RobotFaceAnimation extends StatefulWidget {
  final FluxController controller;
  const _RobotFaceAnimation({required this.controller});
  @override
  State<_RobotFaceAnimation> createState() => _RobotFaceAnimationState();
}

class _RobotFaceAnimationState extends State<_RobotFaceAnimation>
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
        if (s == CoreState.greetingHi || s == CoreState.greetingHello) {
          _hiCtrl.forward(from: 0);
        }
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
            if (_state == CoreState.greetingHi ||
                _state == CoreState.greetingHello)
              _buildGreetingText(),
            if (_state == CoreState.sleeping)
              Transform(
                transform: Matrix4.translationValues(80, -60, 0),
                child: _ZzzParticles(),
              ),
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

  Offset _getShakeOffset(_EyeLook look) {
    if (look.shake == 0) return Offset.zero;
    return Offset(
      (Random().nextDouble() - 0.5) * look.shake,
      (Random().nextDouble() - 0.5) * look.shake,
    );
  }

  Widget _buildEye(
    _EyeLook look, {
    required bool isLeft,
    required double blink,
  }) {
    if (_state == CoreState.listening) return _buildWaveform(look.color);
    if (_state == CoreState.thinking) {
      return _buildThinkingAnimation(look.color);
    }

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

  _EyeLook _getLook() {
    bool isLooking = _state.name.contains('look');
    double gap = isLooking ? 10.0 : 20.0;

    switch (_state) {
      case CoreState.angry:
        return _EyeLook(
          color: Colors.redAccent,
          w: 110,
          h: 12,
          rotation: 0.5,
          radius: 2,
          shake: 4,
          eyeGap: 10,
        );
      case CoreState.sad:
        return _EyeLook(
          color: Colors.blueAccent,
          w: 35,
          h: 45,
          radius: 20,
          eyeGap: gap,
        );
      case CoreState.scared:
        return _EyeLook(
          color: Colors.deepPurpleAccent,
          w: 50,
          h: 50,
          shake: 5,
          eyeGap: gap,
        );
      case CoreState.happy:
        return _EyeLook(
          color: Colors.amberAccent,
          w: 45,
          h: 65,
          radius: 30,
          eyeGap: gap,
        );
      case CoreState.thinking:
        return _EyeLook(color: Colors.purpleAccent, eyeGap: 40);
      default:
        return _EyeLook(color: Colors.cyanAccent, eyeGap: gap);
    }
  }
}

// ==========================================
// 5. HELPER WIDGETS & MODELS
// ==========================================

// For Icon-Based Animation
class _CoreProps {
  final Color color;
  final double size, widthF, heightF, radius, glow, opacity, rotation;
  final bool isShaking,
      isWave,
      isMelt,
      showOrbit,
      showCloud,
      showZzz,
      showSpinner,
      showCheck;
  _CoreProps({
    required this.color,
    required this.size,
    this.widthF = 1.0,
    this.heightF = 1.0,
    this.radius = 100,
    this.glow = 20,
    this.opacity = 1.0,
    this.rotation = 0,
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

class _FloatingText extends StatelessWidget {
  final String text;
  final AnimationController controller;
  const _FloatingText({required this.text, required this.controller});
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

class _ThinkingCloud extends StatelessWidget {
  const _ThinkingCloud();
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

class _OrbitRing extends StatelessWidget {
  const _OrbitRing();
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

// For Robot Face Animation
class _EyeLook {
  final Color color;
  final double w, h, rotation, radius, shake, eyeGap;
  _EyeLook({
    required this.color,
    this.w = 45,
    this.h = 55,
    this.rotation = 0,
    this.radius = 12,
    this.shake = 0,
    this.eyeGap = 20,
  });
}

// Common helper for Zzz...
class _ZzzParticles extends StatefulWidget {
  const _ZzzParticles();
  @override
  State<_ZzzParticles> createState() => _ZzzParticlesState();
}

class _ZzzParticlesState extends State<_ZzzParticles>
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

