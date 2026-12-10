import 'package:flutter/material.dart';

import '../../core/theme/pz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/pz_widgets.dart';
import '../../models/notification_item.dart';
import '../../services/api_client.dart';
import 'reach_driver_screen.dart';

enum _HistoryFilter { all, received, sent }

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  _HistoryFilter _filter = _HistoryFilter.all;
  bool _loading = false;
  String? _updatingId;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await PzScope.read(context).refreshNotifications();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Bildirimler yüklenirken hata oluştu.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateStatus(
    NotificationItem item,
    NotificationStatus status,
  ) async {
    setState(() => _updatingId = item.id);
    try {
      await PzScope.read(context).markNotificationStatus(
        id: item.id,
        status: status,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == NotificationStatus.acknowledged
                ? 'Bildirim onaylandı olarak işaretlendi.'
                : 'Bildirim okundu olarak işaretlendi.',
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _updatingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = PzScope.of(context);
    final history = state.history;

    final List<NotificationItem> items;
    switch (_filter) {
      case _HistoryFilter.all:
        items = history.notifications;
      case _HistoryFilter.received:
        items = history.received;
      case _HistoryFilter.sent:
        items = history.sent;
    }

    return Scaffold(
      backgroundColor: Pz.bgOf(context),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 96),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PzBackButton(onTap: () => Navigator.pop(context)),
                  IconButton(
                    onPressed: _loading ? null : _refresh,
                    tooltip: 'Yenile',
                    icon: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(Icons.refresh, color: Pz.textOf(context)),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Görüşmelerim',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  color: Pz.textOf(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Araçlarına gelen ve diğer sürücülere gönderdiğin tüm anonim bildirimler.',
                style: TextStyle(
                  fontSize: 14.5,
                  color: Pz.subOf(context),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text('Tümü (${history.notifications.length})'),
                    selected: _filter == _HistoryFilter.all,
                    onSelected: (_) =>
                        setState(() => _filter = _HistoryFilter.all),
                  ),
                  ChoiceChip(
                    label: Text(
                      'Gelenler (${history.received.length})',
                    ),
                    selected: _filter == _HistoryFilter.received,
                    onSelected: (_) =>
                        setState(() => _filter = _HistoryFilter.received),
                  ),
                  ChoiceChip(
                    label: Text('Gönderilenler (${history.sent.length})'),
                    selected: _filter == _HistoryFilter.sent,
                    onSelected: (_) =>
                        setState(() => _filter = _HistoryFilter.sent),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (_error != null) PzStatusBanner(message: _error!),
              if (items.isEmpty && !_loading)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Pz.cardOf(context),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Pz.lineOf(context)),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.mark_chat_read_outlined,
                        size: 50,
                        color: Pz.blue,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Henüz bildirim yok',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Pz.textOf(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Bir sürücüye ulaşman gerektiğinde plaka üzerinden anonim bildirim gönderebilirsin.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Pz.subOf(context),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 18),
                      PzButton(
                        text: 'Sürücüye Ulaş',
                        onTap: () => pzPush(context, const ReachDriverScreen()),
                      ),
                    ],
                  ),
                )
              else
                for (final item in items)
                  _NotificationCard(
                    item: item,
                    updating: _updatingId == item.id,
                    onMarkRead: () =>
                        _updateStatus(item, NotificationStatus.read),
                    onAcknowledge: () =>
                        _updateStatus(item, NotificationStatus.acknowledged),
                  ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => pzPush(context, const ReachDriverScreen()),
        backgroundColor: Pz.blue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.send_rounded),
        label: const Text(
          'Yeni Bildirim',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationItem item;
  final bool updating;
  final VoidCallback onMarkRead;
  final VoidCallback onAcknowledge;

  const _NotificationCard({
    required this.item,
    required this.updating,
    required this.onMarkRead,
    required this.onAcknowledge,
  });

  Color _statusColor(NotificationStatus status) {
    switch (status) {
      case NotificationStatus.sent:
        return Pz.warning;
      case NotificationStatus.read:
        return Pz.blue;
      case NotificationStatus.acknowledged:
        return Pz.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final statusColor = _statusColor(item.status);
    final isReceived = item.isReceived;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Pz.cardOf(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: item.isUnread
              ? Pz.blue
              : Pz.lineOf(context),
          width: item.isUnread ? 1.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.2 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: (isReceived ? Pz.coral : Pz.blue)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isReceived ? Icons.call_received : Icons.call_made,
                      size: 13,
                      color: isReceived ? Pz.coral : Pz.accentOf(context),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isReceived ? 'Gelen' : 'Gönderilen',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: isReceived ? Pz.coral : Pz.accentOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Pz.blue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  formatPlateDisplay(item.plate),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.status.labelTr,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                item.type.titleTr,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Pz.accentOf(context),
                ),
              ),
              if (isReceived && item.vehicleLabel != null) ...[
                Expanded(
                  child: Text(
                    '  •  ${item.vehicleLabel!}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Pz.subOf(context),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.message,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.4,
              color: Pz.textOf(context),
              fontWeight: FontWeight.w500,
            ),
          ),
          if (item.locationNote != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 15,
                  color: Pz.subOf(context),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item.locationNote!,
                    style: TextStyle(fontSize: 12.5, color: Pz.subOf(context)),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                formatRelativeTime(item.createdAt),
                style: TextStyle(fontSize: 12, color: Pz.subOf(context)),
              ),
              if (!isReceived) ...[
                const SizedBox(width: 8),
                Text(
                  '• Anonim iletildi',
                  style: TextStyle(fontSize: 12, color: Pz.subOf(context)),
                ),
              ],
            ],
          ),
          if (isReceived &&
              item.status != NotificationStatus.acknowledged) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (item.status == NotificationStatus.sent) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: updating ? null : onMarkRead,
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Okundu'),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: updating ? null : onAcknowledge,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Pz.blue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: updating
                        ? const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('Onayla / Geliyorum'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
