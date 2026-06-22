import 'package:flutter/material.dart';

class LevelProgressCard extends StatelessWidget {
  final String title;
  final int level;
  final int currentXp;
  final int totalXp;
  final List<String> perks;

  const LevelProgressCard({
    super.key,
    required this.title,
    required this.level,
    required this.currentXp,
    required this.totalXp,
    required this.perks,
  });

  @override
  Widget build(BuildContext context) {
    final progress = currentXp / totalXp;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1A24), Color(0xFF2A1A35)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Lv.$level', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              color: const Color(0xFF8B5CF6),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 8),
          Text('$currentXp / $totalXp XP', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
          const SizedBox(height: 16),
          ...perks.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Color(0xFF8B5CF6), size: 16),
                const SizedBox(width: 8),
                Text(p, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
