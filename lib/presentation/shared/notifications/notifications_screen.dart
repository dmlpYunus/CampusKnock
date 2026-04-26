import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/models/user_model.dart';
import '../providers/auth_providers.dart';
import '../providers/repository_providers.dart';
import '../screens/appointment_detail_screen.dart';

// ─── providers ───────────────────────────────────────────────────────────────

final StreamProvider<List<NotificationModel>>
    _notificationsProvider =
    StreamProvider.autoDispose<List<NotificationModel>>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return const Stream.empty();
  return ref
      .watch(notificationRepositoryProvider)
      .watchUserNotifications(user.uid);
});

/// Public: consumed by both shells for badge count
final unreadCountProvider = StreamProvider<int>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return const Stream.empty();
  return ref
      .watch(notificationRepositoryProvider)
      .watchUserNotifications(user.uid)
      .map((list) => list.where((n) => !n.read).length);
});

// ─── relative time helper ────────────────────────────────────────────────────

String _relativeTime(DateTime dt, bool isTr) {
  final diff = DateTime.now().difference(dt);

  if (diff.inSeconds < 60) {
    return isTr ? 'Az önce' : 'Just now';
  }
  if (diff.inMinutes < 60) {
    final m = diff.inMinutes;
    return isTr ? '${m}dk önce' : '${m}m ago';
  }
  if (diff.inHours < 24) {
    final h = diff.inHours;
    return isTr ? '${h}s önce' : '${h}h ago';
  }
  if (diff.inDays < 7) {
    final d = diff.inDays;
    return isTr ? '${d}g önce' : '${d}d ago';
  }
  if (diff.inDays < 30) {
    final w = (diff.inDays / 7).floor();
    return isTr ? '${w}h önce' : '${w}w ago';
  }
  if (diff.inDays < 365) {
    final mo = (diff.inDays / 30).floor();
    return isTr ? '${mo}ay önce' : '${mo}mo ago';
  }
  final y = (diff.inDays / 365).floor();
  return isTr ? '${y}yıl önce' : '${y}y ago';
}

// ─── screen ──────────────────────────────────────────────────────────────────

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key, this.showAppBar = false});

  final bool showAppBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifs = ref.watch(_notificationsProvider);
    final user = ref.watch(currentUserProvider).asData?.value;
    final lang = user?.language.name ?? 'tr';
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final l10n = AppLocalizations.of(context)!;

    final body = Column(
      children: [
        if (user != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => ref
                  .read(notificationRepositoryProvider)
                  .markAllAsRead(user.uid),
              child: Text(l10n.markAllRead),
            ),
          ),
        Expanded(
          child: notifs.when(
            data: (list) {
              if (list.isEmpty) {
                return Center(child: Text(l10n.noNotifications));
              }
              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final n = list[i];
                  return _NotificationTile(
                    key: ValueKey(n.id),
                    notification: n,
                    lang: lang,
                    isTr: isTr,
                    user: user,
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );

    if (showAppBar) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.notifications),
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
        ),
        body: body,
      );
    }
    return body;
  }
}

// ─── notification tile ───────────────────────────────────────────────────────

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({
    required this.notification,
    required this.lang,
    required this.isTr,
    required this.user,
    super.key,
  });

  final NotificationModel notification;
  final String lang;
  final bool isTr;
  final UserModel? user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final n = notification;

    return Dismissible(
      key: ValueKey(n.id),
      // Right swipe → mark as read
      background: _SwipeBackground(
        color: Colors.green,
        icon: Icons.done_all,
        alignment: Alignment.centerLeft,
        label: isTr ? 'Okundu' : 'Read',
      ),
      // Left swipe → delete
      secondaryBackground: _SwipeBackground(
        color: colorScheme.error,
        icon: Icons.delete_outline,
        alignment: Alignment.centerRight,
        label: isTr ? 'Sil' : 'Delete',
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Mark as read — snap back, don't dismiss
          if (!n.read) {
            await ref
                .read(notificationRepositoryProvider)
                .markAsRead(n.id);
          }
          return false;
        } else {
          // Delete — confirm then dismiss
          await ref
              .read(notificationRepositoryProvider)
              .deleteNotification(n.id);
          return true;
        }
      },
      child: ListTile(
        leading: Icon(
          Icons.notifications,
          color: n.read ? colorScheme.outline : colorScheme.primary,
        ),
        title: Text(
          n.title.localized(lang),
          style: TextStyle(
            fontWeight: n.read ? FontWeight.normal : FontWeight.w600,
          ),
        ),
        subtitle: Text(n.body.localized(lang)),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!n.read)
              CircleAvatar(
                radius: 4,
                backgroundColor: colorScheme.primary,
              ),
            if (n.createdAt != null) ...[
              if (!n.read) const SizedBox(height: 6),
              Text(
                _relativeTime(n.createdAt!, isTr),
                style: TextStyle(
                  fontSize: 11,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        onTap: () => _onTap(context, ref, n, user),
      ),
    );
  }

  Future<void> _onTap(
    BuildContext context,
    WidgetRef ref,
    NotificationModel n,
    UserModel? user,
  ) async {
    if (!n.read) {
      await ref.read(notificationRepositoryProvider).markAsRead(n.id);
    }

    if (n.appointmentId == null || !context.mounted) return;

    final appt = await ref
        .read(appointmentRepositoryProvider)
        .getAppointment(n.appointmentId!);

    if (appt == null || !context.mounted) return;

    final viewerRole = user?.role == UserRole.student
        ? AppointmentViewerRole.student
        : AppointmentViewerRole.instructor;

    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => AppointmentDetailScreen(
          appointment: appt,
          viewerRole: viewerRole,
        ),
      ),
    );
  }
}

// ─── swipe background ────────────────────────────────────────────────────────

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.color,
    required this.icon,
    required this.alignment,
    required this.label,
  });

  final Color color;
  final IconData icon;
  final Alignment alignment;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (alignment == Alignment.centerLeft) ...[
            Icon(icon, color: Colors.white),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ] else ...[
            Text(label,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
            const SizedBox(width: 6),
            Icon(icon, color: Colors.white),
          ],
        ],
      ),
    );
  }
}
