import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';
import 'settings_screen.dart';

/// Dashboard: greeting, daily affirmation, self-care checklist, an elder-respect
/// tip, a gratitude prompt and quick statistics.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigate});

  /// Switches the bottom navigation tab (0 = Home ... 4 = Learn).
  final ValueChanged<int> onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _affirmationShift = 0;

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final DateTime now = DateTime.now();
    final int doy = dayOfYear(now);

    final String affirmation =
        kAffirmations[(doy + _affirmationShift) % kAffirmations.length];
    final String elderTip = kElderTips[doy % kElderTips.length];
    final String lifePrompt = kLifePrompts[doy % kLifePrompts.length];

    final Set<String> done = state.practicesDoneToday;
    final int doneCount = kPractices.where((PracticeItem p) => done.contains(p.key)).length;
    final int week = state.actsThisWeek;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: <Widget>[
            // ---- header ----
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${greetingFor(now)},',
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textMuted,
                        ),
                      ),
                      Text(
                        state.userName.isEmpty ? 'friend' : state.userName,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Settings',
                  icon: const Icon(Icons.settings_rounded),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ---- affirmation ----
            SoftCard(
              color: AppColors.selfSoft,
              borderColor: AppColors.selfSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: PillarLabel(
                          icon: Icons.spa,
                          text: 'TODAY\'S AFFIRMATION',
                          color: AppColors.selfDark,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Show another affirmation',
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.selfDark,
                        ),
                        onPressed: () => setState(() => _affirmationShift++),
                      ),
                    ],
                  ),
                  Text(
                    '"$affirmation"',
                    style: const TextStyle(
                      fontSize: 20,
                      height: 1.35,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => widget.onNavigate(1),
                    icon: const Icon(Icons.edit_note),
                    label: const Text('Write in my journal'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ---- checklist ----
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'Today\'s self-care',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '$doneCount / ${kPractices.length}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: doneCount / kPractices.length,
                      minHeight: 8,
                      backgroundColor: AppColors.selfSoft,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final PracticeItem p in kPractices)
                    CheckboxListTile(
                      value: done.contains(p.key),
                      onChanged: (_) =>
                          context.read<AppState>().togglePractice(p.key),
                      title: Text(p.label),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.primary,
                      dense: true,
                    ),
                  if (doneCount == kPractices.length)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        'Beautiful. You took care of yourself today.',
                        style: TextStyle(
                          color: AppColors.lifeDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ---- elders ----
            SoftCard(
              color: AppColors.eldersSoft,
              borderColor: AppColors.eldersSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const PillarLabel(
                    icon: Icons.elderly,
                    text: 'RESPECT FOR ELDERS',
                    color: AppColors.eldersDark,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    elderTip,
                    style: const TextStyle(fontSize: 16, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    week == 0
                        ? 'No acts of respect logged this week yet.'
                        : 'This week you honored your elders $week '
                            '${week == 1 ? 'time' : 'times'}.',
                    style: const TextStyle(
                      color: AppColors.eldersDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () => widget.onNavigate(2),
                    icon: const Icon(Icons.volunteer_activism),
                    label: const Text('Log an act of respect'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ---- life ----
            SoftCard(
              color: AppColors.lifeSoft,
              borderColor: AppColors.lifeSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const PillarLabel(
                    icon: Icons.eco_rounded,
                    text: 'APPRECIATE LIFE',
                    color: AppColors.lifeDark,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    lifePrompt,
                    style: const TextStyle(fontSize: 16, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () => widget.onNavigate(3),
                    icon: const Icon(Icons.favorite_rounded),
                    label: const Text('Add to my gratitude wall'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ---- stats ----
            Row(
              children: <Widget>[
                Expanded(
                  child: _StatTile(
                    value: state.journal.length,
                    label: 'Journal\nentries',
                    color: AppColors.selfDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    value: state.acts.length,
                    label: 'Acts of\nrespect',
                    color: AppColors.eldersDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    value: state.gratitude.length,
                    label: 'Gratitude\nnotes',
                    color: AppColors.lifeDark,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.color,
  });

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: <Widget>[
          Text(
            '$value',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
