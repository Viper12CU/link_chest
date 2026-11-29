import 'dart:async';

import 'package:flutter/material.dart';
import 'package:link_chest/services/sync/sync_service.dart';

/// Indicador compacto de sincronización que emerge por detrás del FAB.
/// Sin texto: solo un icono que gira mientras `SyncPhase.syncing`.
/// Debe colocarse en un [Stack] *antes* del FAB para quedar detrás de él.
class SyncFabIndicator extends StatefulWidget {
  /// Altura que «sube» el indicador al mostrarse (por encima del FAB).
  final double rise;

  /// Retardo para evitar parpadeos en sincronizaciones muy cortas.
  final Duration showDelay;

  const SyncFabIndicator({
    super.key,
    this.rise = 62,
    this.showDelay = const Duration(milliseconds: 500),
  });

  @override
  State<SyncFabIndicator> createState() => _SyncFabIndicatorState();
}

class _SyncFabIndicatorState extends State<SyncFabIndicator>
    with TickerProviderStateMixin {
  late final SyncService _sync;
  late final AnimationController _vis;
  late final AnimationController _spin;
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    _sync = SyncService.instance;
    _vis = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _sync.addListener(_evaluate);
    _evaluate();
  }

  @override
  void dispose() {
    _delay?.cancel();
    _sync.removeListener(_evaluate);
    _vis.dispose();
    _spin.dispose();
    super.dispose();
  }

  void _evaluate() {
    final bool syncing = _sync.isActive && _sync.phase == SyncPhase.syncing;

    if (syncing) {
      if (_vis.value == 0 && _delay == null) {
        _delay = Timer(widget.showDelay, () {
          _delay = null;
          if (!mounted) return;
          if (_sync.isActive && _sync.phase == SyncPhase.syncing) {
            _spin.repeat();
            _vis.forward();
          }
        });
      }
    } else {
      _delay?.cancel();
      _delay = null;
      if (_vis.value > 0) {
        _vis.reverse().whenComplete(() {
          if (mounted) _spin.stop();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _vis,
        builder: (context, child) {
          final double t = Curves.easeOutCubic.transform(_vis.value);
          return Opacity(
            opacity: _vis.value,
            child: Transform.translate(
              offset: Offset(0, -widget.rise * t),
              child: Transform.scale(scale: 0.4 + 0.6 * t, child: child),
            ),
          );
        },
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: cs.surface,
            shape: BoxShape.circle,
            border: Border.all(color: cs.outline),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: RotationTransition(
              turns: _spin,
              child: Icon(Icons.sync_rounded, size: 20, color: cs.primary),
            ),
          ),
        ),
      ),
    );
  }
}
