import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class MonsterAnimationController {
  late AnimationController breathingController;
  late AnimationController blinkController;
  late AnimationController evolutionController;
  late AnimationController legendaryController;

  double blinkValue = 0.0;
  double evolutionTarget = 0.0;
  double currentStrength = 0.0;
  bool legendaryTriggered = false;

  Timer? _blinkTimer;
  final Random _rand = Random();
  VoidCallback? onLegendaryComplete;

  void initialize(TickerProvider vsync) {
    breathingController = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    blinkController = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 120),
    );

    evolutionController = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 800),
    );

    legendaryController = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 2500),
    );

    blinkController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        blinkController.reverse();
      }
    });

    _scheduleNextBlink();
  }

  void _scheduleNextBlink() {
    final delay = 2000 + _rand.nextInt(4000);
    _blinkTimer = Timer(Duration(milliseconds: delay), () {
      if (!blinkController.isAnimating) {
        blinkController.forward();
      }
      _scheduleNextBlink();
    });
  }

  void updateStrength(double newStrength) {
    final wasLegendary = currentStrength >= 0.75;
    currentStrength = newStrength;

    if (newStrength >= 0.75 && !wasLegendary && !legendaryTriggered) {
      legendaryTriggered = true;
      _triggerLegendarySequence();
    } else if (newStrength < 0.75) {
      legendaryTriggered = false;
    }
  }

  void _triggerLegendarySequence() {
    legendaryController.forward(from: 0.0).then((_) {
      onLegendaryComplete?.call();
    });
  }

  double get breathValue => breathingController.value;

  double get blinkAnimValue {
    final curve = Curves.easeInOut.transform(blinkController.value);
    return curve;
  }

  bool get isLegendaryPlaying => legendaryController.value > 0 && legendaryController.value < 1.0;
  double get legendaryProgress => legendaryController.value;

  void dispose() {
    _blinkTimer?.cancel();
    breathingController.dispose();
    blinkController.dispose();
    evolutionController.dispose();
    legendaryController.dispose();
  }
}
