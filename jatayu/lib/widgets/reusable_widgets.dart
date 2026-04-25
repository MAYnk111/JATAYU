import 'package:flutter/material.dart';
import 'package:jeev_pulse/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

// ========== APP CARD ==========
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? backgroundColor;
  final double borderRadius;
  final double elevation;
  final GestureTapCallback? onTap;

  const AppCard({
    Key? key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor,
    this.borderRadius = 12,
    this.elevation = 4,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: backgroundColor ?? AppTheme.medicalSurface,
        elevation: elevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

// ========== VITAL CARD ==========
class VitalCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final String status; // "normal", "warning", "critical"
  final IconData icon;

  const VitalCard({
    Key? key,
    required this.label,
    required this.value,
    required this.unit,
    required this.status,
    required this.icon,
  }) : super(key: key);

  Color _getStatusColor() {
    switch (status) {
      case 'normal':
        return AppTheme.statusStable;
      case 'warning':
        return AppTheme.statusWarning;
      case 'critical':
        return AppTheme.statusCritical;
      default:
        return AppTheme.primaryAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppTheme.medicalElevated,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
              Icon(
                icon,
                color: _getStatusColor(),
                size: 20,
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              SizedBox(width: 4),
              Text(
                unit,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Container(
            height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: _getStatusColor().withOpacity(0.3),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                height: 4,
                width: 20,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: _getStatusColor(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ========== STATUS PILL ==========
class StatusPill extends StatelessWidget {
  final String status; // "Stable", "Monitor", "Risk Detected"
  final String message;

  const StatusPill({
    Key? key,
    required this.status,
    required this.message,
  }) : super(key: key);

  Color _getStatusColor() {
    if (status == 'Stable') {
      return AppTheme.statusStable;
    } else if (status == 'Monitor') {
      return AppTheme.statusWarning;
    } else {
      return AppTheme.statusCritical;
    }
  }

  IconData _getStatusIcon() {
    if (status == 'Stable') {
      return Icons.check_circle;
    } else if (status == 'Monitor') {
      return Icons.warning;
    } else {
      return Icons.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.15),
        border: Border.all(
          color: _getStatusColor(),
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getStatusIcon(),
            color: _getStatusColor(),
            size: 20,
          ),
          SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                status,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _getStatusColor(),
                ),
              ),
              Text(
                message,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ========== INSIGHT CARD ==========
class InsightCard extends StatelessWidget {
  final String title;
  final String description;
  final bool isWarning;

  const InsightCard({
    Key? key,
    required this.title,
    required this.description,
    required this.isWarning,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: isWarning
          ? AppTheme.statusWarning.withOpacity(0.1)
          : AppTheme.statusStable.withOpacity(0.1),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: isWarning ? AppTheme.statusWarning : AppTheme.statusStable,
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: 6),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ========== ACTION BUTTON ==========
class ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool isOutlined;

  const ActionButton({
    Key? key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.isOutlined = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: isOutlined ? Colors.transparent : (backgroundColor ?? AppTheme.primaryAccent),
            border: isOutlined
                ? Border.all(color: AppTheme.primaryAccent, width: 2)
                : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: foregroundColor ?? (isOutlined ? AppTheme.primaryAccent : Colors.white),
                size: 24,
              ),
              SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: foregroundColor ?? (isOutlined ? AppTheme.primaryAccent : Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ========== DOCTOR CARD ==========
class DoctorCard extends StatelessWidget {
  final String name;
  final String specialization;
  final String image;
  final double rating;
  final String location;
  final bool online;
  final VoidCallback? onCall;
  final VoidCallback? onShare;

  const DoctorCard({
    Key? key,
    required this.name,
    required this.specialization,
    required this.image,
    required this.rating,
    required this.location,
    required this.online,
    this.onCall,
    this.onShare,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                image,
                style: TextStyle(fontSize: 40),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: Theme.of(context).textTheme.headlineSmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (online)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.statusStable,
                            ),
                          ),
                      ],
                    ),
                    Text(
                      specialization,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    SizedBox(height: 4),
                    Expanded(
                      child: Row(children: [
                        Icon(Icons.star, size: 14, color: AppTheme.primaryAccent),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '$rating • $location',
                            style: Theme.of(context).textTheme.labelMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCall,
                  icon: Icon(Icons.call),
                  label: Text('Call'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryAccent,
                    side: BorderSide(color: AppTheme.primaryAccent),
                  ),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onShare,
                  icon: Icon(Icons.share),
                  label: Text('Share'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryAccent,
                    side: BorderSide(color: AppTheme.primaryAccent),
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

// ========== ALERT MODAL ==========
class AlertModal extends StatelessWidget {
  final String title;
  final String description;
  final String primaryButtonText;
  final String secondaryButtonText;
  final VoidCallback onPrimaryPressed;
  final VoidCallback onSecondaryPressed;
  final Color? alertColor;
  final IconData icon;

  const AlertModal({
    Key? key,
    required this.title,
    required this.description,
    required this.primaryButtonText,
    required this.secondaryButtonText,
    required this.onPrimaryPressed,
    required this.onSecondaryPressed,
    this.alertColor,
    required this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.medicalSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: alertColor ?? AppTheme.statusCritical,
            ),
            SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: alertColor ?? AppTheme.statusCritical,
                  ),
            ),
            SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onSecondaryPressed,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    child: Text(
                      secondaryButtonText,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onPrimaryPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: alertColor ?? AppTheme.statusCritical,
                    ),
                    child: Text(secondaryButtonText),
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

// ========== FAMILY MEMBER CARD ==========
class FamilyMemberCard extends StatelessWidget {
  final String name;
  final String relationship;
  final String healthStatus;
  final bool hasAccess;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const FamilyMemberCard({
    Key? key,
    required this.name,
    required this.relationship,
    required this.healthStatus,
    required this.hasAccess,
    this.onEdit,
    this.onDelete,
  }) : super(key: key);

  Color _getHealthStatusColor() {
    if (healthStatus == 'Stable') {
      return AppTheme.statusStable;
    } else if (healthStatus == 'Monitor') {
      return AppTheme.statusWarning;
    } else {
      return AppTheme.statusCritical;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    SizedBox(height: 4),
                    Text(
                      relationship,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getHealthStatusColor().withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        healthStatus,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _getHealthStatusColor(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  if (hasAccess)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryAccent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Access Given',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primaryAccent,
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.textSecondary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'No Access',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  SizedBox(height: 8),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: Text('Edit'),
                        onTap: onEdit,
                      ),
                      PopupMenuItem(
                        child: Text('Delete'),
                        onTap: onDelete,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
