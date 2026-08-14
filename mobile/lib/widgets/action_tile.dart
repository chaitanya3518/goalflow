import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_theme.dart';
import '../models/action_model.dart';

class ActionTile extends StatelessWidget {
  final ActionModel action;
  final Function(String status) onStatusChanged;

  const ActionTile({
    super.key,
    required this.action,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDone = action.status == 'COMPLETED';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDone
              ? AppTheme.accentEmerald.withOpacity(0.4)
              : (isDark ? Colors.white.withOpacity(0.08) : Colors.grey.shade300),
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: GestureDetector(
          onTap: () {
            final newStatus = isDone ? 'UPCOMING' : 'COMPLETED';
            onStatusChanged(newStatus);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDone ? AppTheme.accentEmerald : Colors.transparent,
              border: Border.all(
                color: isDone ? AppTheme.accentEmerald : AppTheme.primaryTeal,
                width: 2,
              ),
            ),
            child: isDone
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : null,
          ),
        ),
        title: Text(
          action.title,
          style: GoogleFonts.outfit(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
            color: isDone
                ? (isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary)
                : (isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (action.goalTitle != null) ...[
              const SizedBox(height: 2),
              Text(
                action.goalTitle!,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.primaryTeal,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.schedule, size: 12, color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
                const SizedBox(width: 4),
                Text(
                  '${action.preferredTime} • ${action.estimatedDurationMinutes} mins',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: Icon(Icons.more_vert_rounded, size: 20, color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
          onSelected: onStatusChanged,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'COMPLETED',
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline, color: AppTheme.accentEmerald, size: 18),
                  SizedBox(width: 8),
                  Text('Mark Done'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'IN_PROGRESS',
              child: Row(
                children: [
                  Icon(Icons.play_circle_outline, color: AppTheme.warningAmber, size: 18),
                  SizedBox(width: 8),
                  Text('In Progress'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'SKIPPED',
              child: Row(
                children: [
                  Icon(Icons.block, color: Colors.grey, size: 18),
                  SizedBox(width: 8),
                  Text('Skip Action'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'MISSED',
              child: Row(
                children: [
                  Icon(Icons.cancel_outlined, color: AppTheme.warmCoral, size: 18),
                  SizedBox(width: 8),
                  Text('Mark Missed'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
