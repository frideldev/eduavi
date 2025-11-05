import 'package:flutter/material.dart';
import '../../core/models/professional_verification.dart';

class VerificationStatusChip extends StatelessWidget {
  final VerificationStatus status;
  final double? fontSize;
  final EdgeInsets? padding;

  const VerificationStatusChip({
    super.key,
    required this.status,
    this.fontSize,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    switch (status) {
      case VerificationStatus.pending:
        backgroundColor = Colors.orange.shade100;
        textColor = Colors.orange.shade700;
        break;
      case VerificationStatus.inReview:
        backgroundColor = Colors.blue.shade100;
        textColor = Colors.blue.shade700;
        break;
      case VerificationStatus.approved:
        backgroundColor = Colors.green.shade100;
        textColor = Colors.green.shade700;
        break;
      case VerificationStatus.rejected:
        backgroundColor = Colors.red.shade100;
        textColor = Colors.red.shade700;
        break;
      case VerificationStatus.suspended:
        backgroundColor = Colors.grey.shade200;
        textColor = Colors.grey.shade700;
        break;
    }

    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: textColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            status.icon,
            style: TextStyle(
              fontSize: fontSize ?? 12,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            status.displayName,
            style: TextStyle(
              color: textColor,
              fontSize: fontSize ?? 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class VerificationStatusDropdown extends StatelessWidget {
  final VerificationStatus currentStatus;
  final Function(VerificationStatus) onStatusChanged;
  final bool enabled;

  const VerificationStatusDropdown({
    super.key,
    required this.currentStatus,
    required this.onStatusChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<VerificationStatus>(
      value: currentStatus,
      decoration: const InputDecoration(
        labelText: 'Estado de Verificación',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      isExpanded: true,
      items: VerificationStatus.values.map((status) {
        return DropdownMenuItem<VerificationStatus>(
          value: status,
          child: Row(
            children: [
              Text(status.icon),
              const SizedBox(width: 8),
              Text(status.displayName),
            ],
          ),
        );
      }).toList(),
      onChanged: enabled
          ? (VerificationStatus? value) {
              if (value != null) {
                onStatusChanged(value);
              }
            }
          : null,
    );
  }
}
