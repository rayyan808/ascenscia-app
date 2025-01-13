import 'package:flutter/material.dart';

class HighlightedText extends StatelessWidget {
  final String label;
  final Function()? onLongPress;
  final void Function()? onTap;
  final Color? color;
  final IconData? icon;
  final bool isSingleView;

  const HighlightedText(
      {super.key,
      this.label = '',
      this.onLongPress,
      this.onTap,
      this.color,
      this.icon = Icons.science,
      this.isSingleView = false,
      });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: EdgeInsets.fromLTRB(0, 2, 0, 2),
        padding: EdgeInsets.fromLTRB(4, 4, 4, 4),
        decoration: BoxDecoration(
          border: Border.all(
              color: color ?? Theme.of(context).colorScheme.primary,
              width: 1.0),
          borderRadius: BorderRadius.circular(4.0),
          color: color?.withOpacity(0.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: isSingleView ? 18.0 : 14.0,
                color: color ?? Theme.of(context).colorScheme.primary),
            SizedBox(width: 4.0),
            Text(
              label,
              style: TextStyle(
                  fontSize: isSingleView ? 18.0 : 14.0,
                  color: color ?? Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
