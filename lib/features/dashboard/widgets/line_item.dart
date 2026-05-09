import 'package:flutter/material.dart';
import '../../../utils/app_colors.dart';

class LineItem extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final IconData icon;
  final String? subtitle;
  final VoidCallback? onTap;

  const LineItem({
    super.key,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.icon,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = valueColor.withValues(alpha: 0.10);
    final radius = BorderRadius.circular(16);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: CdbColors.panelOf(context),
        elevation: 0,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          mouseCursor: onTap != null
              ? SystemMouseCursors.click
              : MouseCursor.defer,
          child: Ink(
            decoration: BoxDecoration(
              color: CdbColors.panelOf(context),
              borderRadius: radius,
              border: Border.all(color: valueColor.withValues(alpha: 0.14)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.045),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: valueColor),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                            color: CdbColors.textStrongOf(context),
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: CdbColors.textMutedOf(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: valueColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
