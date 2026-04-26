import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/notification_model.dart';
import '../providers/auth_providers.dart';
import '../providers/repository_providers.dart';

// Private stream provider — one subscription per authenticated session.
final StreamProvider<List<NotificationModel>>
    _inAppNotifsProvider =
    StreamProvider.autoDispose<List<NotificationModel>>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return const Stream.empty();
  return ref
      .watch(notificationRepositoryProvider)
      .watchUserNotifications(user.uid);
});

/// Wraps any shell widget and shows a slide-down banner whenever a new
/// notification document appears in Firestore for the current user.
///
/// Works on every platform without FCM / APNs — it only needs the
/// Firestore stream which is always active while the app is open.
class InAppNotificationListener extends ConsumerStatefulWidget {
  const InAppNotificationListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<InAppNotificationListener> createState() =>
      _InAppNotificationListenerState();
}

class _InAppNotificationListenerState
    extends ConsumerState<InAppNotificationListener>
    with SingleTickerProviderStateMixin {
  final _seenIds = <String>{};
  bool _initialized = false;
  NotificationModel? _current;
  Timer? _timer;
  late final AnimationController _animCtrl;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animCtrl.dispose();
    super.dispose();
  }

  void _show(NotificationModel notif) {
    _timer?.cancel();
    setState(() => _current = notif);
    unawaited(_animCtrl.forward(from: 0));
    _timer = Timer(const Duration(seconds: 4), _dismiss);
  }

  void _dismiss() {
    _timer?.cancel();
    unawaited(_animCtrl.reverse().then((_) {
      if (mounted) setState(() => _current = null);
    }));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(_inAppNotifsProvider, (_, next) {
      final list = next.asData?.value ?? [];

      // First emission: just record existing IDs, don't show anything.
      if (!_initialized) {
        _seenIds.addAll(list.map((n) => n.id));
        _initialized = true;
        return;
      }

      // Subsequent emissions: show the first unseen notification.
      for (final notif in list) {
        if (!_seenIds.contains(notif.id)) {
          _seenIds.add(notif.id);
          _show(notif);
          break;
        }
      }
    });

    final locale = Localizations.localeOf(context).languageCode;
    final colorScheme = Theme.of(context).colorScheme;
    final topPadding = MediaQuery.of(context).viewPadding.top;
    final current = _current;

    return Stack(
      children: [
        widget.child,
        if (current != null)
          Positioned(
            top: topPadding + 6,
            left: 12,
            right: 12,
            child: SlideTransition(
              position: _slideAnim,
              child: _BannerCard(
                notification: current,
                locale: locale,
                colorScheme: colorScheme,
                onDismiss: _dismiss,
              ),
            ),
          ),
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.notification,
    required this.locale,
    required this.colorScheme,
    required this.onDismiss,
  });

  final NotificationModel notification;
  final String locale;
  final ColorScheme colorScheme;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final title = notification.title.localized(locale);
    final body = notification.body.localized(locale);

    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(14),
      color: colorScheme.inverseSurface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                Icons.notifications_rounded,
                color: colorScheme.onInverseSurface,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: colorScheme.onInverseSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: TextStyle(
                      color: colorScheme.onInverseSurface
                          .withValues(alpha: 0.85),
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.close_rounded,
                size: 16,
                color: colorScheme.onInverseSurface,
              ),
              onPressed: onDismiss,
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}
