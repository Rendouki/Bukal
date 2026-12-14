import 'package:flutter/material.dart';

import '../data/content.dart';
import '../theme.dart';

/// Three tabs of short, practical lessons: self-love, elders, appreciating life.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Learn & Reflect'),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            tabs: <Tab>[
              Tab(text: 'Self-love'),
              Tab(text: 'Elders'),
              Tab(text: 'Life'),
            ],
          ),
        ),
        body: const TabBarView(
          children: <Widget>[
            _LessonList(
              lessons: kSelfLoveLessons,
              soft: AppColors.selfSoft,
              dark: AppColors.selfDark,
              icon: Icons.spa,
            ),
            _LessonList(
              lessons: kElderLessons,
              soft: AppColors.eldersSoft,
              dark: AppColors.eldersDark,
              icon: Icons.elderly,
            ),
            _LessonList(
              lessons: kLifeLessons,
              soft: AppColors.lifeSoft,
              dark: AppColors.lifeDark,
              icon: Icons.eco_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonList extends StatelessWidget {
  const _LessonList({
    required this.lessons,
    required this.soft,
    required this.dark,
    required this.icon,
  });

  final List<LearnItem> lessons;
  final Color soft;
  final Color dark;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: lessons.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (BuildContext context, int i) {
        final LearnItem item = lessons[i];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.outline),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              leading: CircleAvatar(
                backgroundColor: soft,
                child: Icon(icon, color: dark),
              ),
              title: Text(
                item.title,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.summary,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                for (int n = 0; n < item.steps.length; n++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        CircleAvatar(
                          radius: 11,
                          backgroundColor: soft,
                          child: Text(
                            '${n + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: dark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.steps[n],
                            style: const TextStyle(fontSize: 15, height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
