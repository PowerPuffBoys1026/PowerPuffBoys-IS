import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/dashboard.dart';
import '../state/app_state.dart';
import '../utils/format.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final dashboard = app.dashboard;

    if (dashboard == null) {
      if (app.loading) return const Center(child: CircularProgressIndicator());
      return _Message(
        icon: Icons.cloud_off,
        text: app.error ?? 'No data yet. Pull to refresh.',
        onRetry: app.refreshAll,
      );
    }

    final overdueWorks = dashboard.dueSoon.where((w) => w.overdue).toList();
    final upcomingWorks = dashboard.dueSoon.where((w) => !w.overdue).toList();

    return RefreshIndicator(
      onRefresh: app.refreshAll,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${dashboard.dayName}, ${dashboard.date}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 20),
          _Section(
            title: "Today's classes",
            empty: 'No classes scheduled today.',
            children: [
              for (final c in dashboard.classes)
                Card(
                  child: ListTile(
                    leading: _Dot(color: hexToColor(c.color)),
                    title: Text('${c.code} · ${c.title}'),
                    subtitle: Text(
                      '${formatClock(c.startTime)} – ${formatClock(c.endTime)}${c.room != null ? ' · ${c.room}' : ''}',
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (overdueWorks.isNotEmpty) ...[
            _Section(
              title: 'Overdue',
              empty: '',
              children: [
                for (final w in overdueWorks) _OverdueWorkCard(work: w),
              ],
            ),
            const SizedBox(height: 20),
          ],
          if (upcomingWorks.isNotEmpty || overdueWorks.isEmpty)
            _Section(
              title: 'Due soon',
              empty: 'Nothing due in the next 7 days.',
              children: [
                for (final w in upcomingWorks)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        _typeIcon(w.type),
                        color: hexToColor(w.color),
                      ),
                      title: Text(w.title),
                      subtitle: Text(
                        '${w.subjectCode ?? 'General'} · ${dueLabel(w.dueAt)}',
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 20),
          _Section(
            title: 'Attendance warnings',
            empty: 'All subjects are above the cutoff. Nice.',
            children: [
              for (final s in dashboard.attendanceWarnings)
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.warning_amber,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    title: Text('${s.code} · ${s.title}'),
                    subtitle: Text(
                      'Absence rate ${s.absenceRate ?? 0}% · ${s.absent} absent, ${s.late} late',
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

IconData _typeIcon(String type) => switch (type) {
  'quiz' => Icons.quiz_outlined,
  'exam' => Icons.school_outlined,
  'project' => Icons.science_outlined,
  _ => Icons.assignment_outlined,
};

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.children,
    required this.empty,
  });

  final String title;
  final List<Widget> children;
  final String empty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 10),
        if (children.isEmpty)
          Card(
            child: ListTile(
              title: Text(empty, style: Theme.of(context).textTheme.bodySmall),
            ),
          )
        else
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            children[i],
          ],
      ],
    );
  }
}

class _OverdueWorkCard extends StatelessWidget {
  const _OverdueWorkCard({required this.work});

  final DueSoonWork work;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = hexToColor(work.color);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_typeIcon(work.type), color: accent, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          work.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const _OverdueBadge(),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: work.subjectCode ?? 'General',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                        TextSpan(
                          text: '  ·  ${dueLabel(work.dueAt)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error.withValues(
                              alpha: 0.9,
                            ),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverdueBadge extends StatelessWidget {
  const _OverdueBadge();

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: error.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: error.withValues(alpha: 0.3)),
      ),
      child: Text(
        'Overdue',
        style: TextStyle(
          color: error,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          height: 1.1,
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 14,
    height: 14,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: () => onRetry!(),
                child: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
