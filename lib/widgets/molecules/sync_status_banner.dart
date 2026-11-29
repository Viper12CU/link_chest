import 'package:flutter/material.dart';
import 'package:link_chest/services/sync/sync_service.dart';
import 'package:link_chest/utils/shared/sync_ui_helpers.dart';
import 'package:link_chest/widgets/pages/login_page.dart';
import 'package:link_chest/widgets/molecules/sync_error_sheet.dart';

/// Banner de estado de sincronización en la pantalla principal.
/// Prioridad: needsLogin → errores → offline → nada.
/// El estado «syncing» se muestra como indicador junto al FAB, no aquí.
class SyncStatusBanner extends StatefulWidget {
  const SyncStatusBanner({super.key});

  @override
  State<SyncStatusBanner> createState() => _SyncStatusBannerState();
}

class _SyncStatusBannerState extends State<SyncStatusBanner> {
  SyncService? _sync;

  @override
  void initState() {
    super.initState();
    _sync = SyncService.instance;
    _sync!.addListener(_onSyncChanged);
  }

  @override
  void dispose() {
    _sync?.removeListener(_onSyncChanged);
    super.dispose();
  }

  void _onSyncChanged() {
    if (mounted) setState(() {});
  }

  void _openErrorSheet() {
    SyncErrorSheet.show(context: context);
  }

  void _goToLogin() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    final sync = _sync;
    if (sync == null || !sync.isActive) return const SizedBox.shrink();

    final ThemeData theme = Theme.of(context);
    final ColorScheme cs = theme.colorScheme;

    // 1. Sesión vencida
    if (sync.phase == SyncPhase.needsLogin) {
      return _banner(
        context,
        icon: Icons.lock_outline,
        color: cs.error,
        tinted: true,
        text: 'Tu sesión expiró. Inicia sesión para sincronizar',
        actionLabel: 'Iniciar sesión',
        onAction: _goToLogin,
      );
    }

    // 2. Cambios con error definitivo
    final errors = sync.errorCount;
    if (errors > 0) {
      return _banner(
        context,
        icon: Icons.error_outline,
        color: cs.error,
        tinted: true,
        text: errors == 1
            ? '1 cambio no se pudo sincronizar'
            : '$errors cambios no se pudieron sincronizar',
        actionLabel: 'Revisar',
        onAction: _openErrorSheet,
      );
    }

    // 3. Sin conexión (con o sin pendientes)
    if (sync.phase == SyncPhase.offline) {
      final pending = sync.pendingCount;
      final text = pending > 0
          ? 'Sin conexión · $pending ${pending == 1 ? 'cambio pendiente' : 'cambios pendientes'} de sincronizar'
          : 'Sin conexión · sin cambios pendientes';
      return _banner(
        context,
        icon: Icons.wifi_off_rounded,
        color: syncPendingColor,
        text: text,
      );
    }

    return const SizedBox.shrink();
  }

  Widget _banner(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String text,
    bool tinted = false,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme cs = theme.colorScheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: tinted ? color.withValues(alpha: 0.08) : cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: tinted ? color.withValues(alpha: 0.20) : cs.outline,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurface,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: color,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                actionLabel,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
