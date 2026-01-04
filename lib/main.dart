import 'package:flutter/material.dart';
import 'package:llm_emotions/flux_animation.dart';

void main() {
  runApp(const FluxCoreApp());
}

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
  AnimationType _animationType = AnimationType.icon;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleAnimationType() {
    setState(() {
      _animationType = _animationType == AnimationType.icon
          ? AnimationType.robotFace
          : AnimationType.icon;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
              child: FluxAnimation(
            controller: _controller,
            type: _animationType,
          )),
          Positioned(
            top: 40,
            right: 20,
            child: Switch(
              value: _animationType == AnimationType.robotFace,
              onChanged: (value) => _toggleAnimationType(),
              activeTrackColor: Colors.purpleAccent,
              inactiveThumbColor: Colors.cyanAccent,
            ),
          ),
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
