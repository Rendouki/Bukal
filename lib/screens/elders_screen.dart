import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/elder.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';
import 'elder_detail_screen.dart';
import 'elder_form_screen.dart';

/// List of the elders the user wants to honor, with their latest act of respect.
class EldersScreen extends StatelessWidget {
  const EldersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final List<Elder> elders = state.elders;

    return Scaffold(
      appBar: AppBar(title: const Text('Elders & Respect')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ElderFormScreen()),
          );
        },
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add elder'),
      ),
      body: elders.isEmpty
          ? EmptyState(
              icon: Icons.elderly,
              title: 'Whom do you want to honor?',
              message:
                  'Add a lolo, lola, parent, teacher or neighbor. Then log '
                  'the little ways you show them respect and love.',
              actionLabel: 'Add my first elder',
              onAction: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ElderFormScreen(),
                  ),
                );
              },
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
              children: <Widget>[
                SoftCard(
                  color: AppColors.eldersSoft,
                  borderColor: AppColors.eldersSoft,
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.volunteer_activism,
                        color: AppColors.eldersDark,
                        size: 30,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          state.actsThisWeek == 0
                              ? 'No acts of respect yet this week. Tap an elder to log one.'
                              : '${state.actsThisWeek} act'
                                  '${state.actsThisWeek == 1 ? '' : 's'} of '
                                  'respect this week. Keep going!',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.eldersDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (final Elder e in elders) ...<Widget>[
                  _ElderTile(elder: e),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }
}

class _ElderTile extends StatelessWidget {
  const _ElderTile({required this.elder});

  final Elder elder;

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final RespectAct? last = state.lastActFor(elder.id);
    final String subtitle = last == null
        ? 'No acts of respect logged yet'
        : 'Last: ${actTypeFor(last.type).label} · ${timeAgo(last.date)}';

    return SoftCard(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ElderDetailScreen(elderId: elder.id),
          ),
        );
      },
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.eldersSoft,
            child: Text(
              elder.name.isEmpty ? '?' : elder.name[0].toUpperCase(),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.eldersDark,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  elder.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  elder.relationship,
                  style: const TextStyle(
                    color: AppColors.eldersDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
