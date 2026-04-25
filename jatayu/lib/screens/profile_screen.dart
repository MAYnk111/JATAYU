import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:jeev_pulse/models/health_models.dart';
import 'package:jeev_pulse/providers/health_provider.dart';
import 'package:jeev_pulse/screens/sos_contact_selection.dart';
import 'package:jeev_pulse/theme/app_theme.dart';
import 'package:jeev_pulse/widgets/reusable_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final healthProvider = context.watch<HealthProvider>();
    final user = healthProvider.userProfile;

    return Scaffold(
      backgroundColor: AppTheme.medicalBg,
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        backgroundColor: AppTheme.medicalBg,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _handleLogout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _userCard(context, user),
            const SizedBox(height: 20),
            _qrCard(context, user),
            const SizedBox(height: 24),
            _sectionHeader('Account'),
            const SizedBox(height: 12),
            _menuItem(
              context,
              icon: Icons.person,
              title: 'Personal Information',
              subtitle: 'Edit name, blood group, and ABHA ID',
              onTap: () => _showEditProfileDialog(context, healthProvider),
            ),
            _menuItem(
              context,
              icon: Icons.family_restroom,
              title: 'Family Members',
              subtitle: 'Add, edit, and view emergency contacts',
              onTap: () => _showFamilyMembersSheet(context, healthProvider),
            ),
            _menuItem(
              context,
              icon: Icons.description,
              title: 'Medical Records',
              subtitle: 'Quick medical summary',
              onTap: () => _showInfo(
                context,
                title: 'Medical Records',
                message: 'Medical records are ready for integration with your backend or hospital portal.',
              ),
            ),
            _menuItem(
              context,
              icon: Icons.watch,
              title: 'Connected Devices',
              subtitle: 'Manage smartwatch and sensors',
              onTap: () => _showInfo(
                context,
                title: 'Connected Devices',
                message: 'Device management can be connected to your smartwatch pairing flow.',
              ),
            ),
            _menuItem(
              context,
              icon: Icons.insert_chart,
              title: 'Health Reports & History',
              subtitle: 'View recent health summaries',
              onTap: () => _showHealthReportsSheet(context, healthProvider),
            ),
            _menuItem(
              context,
              icon: Icons.emergency,
              title: 'Emergency Contact',
              subtitle: 'Choose SOS contacts and quick actions',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SOSContactSelectionScreen()),
                );
              },
            ),
            const SizedBox(height: 8),
            _menuItem(
              context,
              icon: Icons.logout,
              title: 'Logout',
              subtitle: 'Sign out from this device',
              onTap: () => _handleLogout(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _userCard(BuildContext context, UserProfile user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.medicalSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [AppTheme.softShadow],
      ),
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primaryAccent,
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 34),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: GoogleFonts.poppins(
                    color: AppTheme.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: GoogleFonts.poppins(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ABHA ID: ${user.abhaId}',
                  style: GoogleFonts.poppins(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Blood Group: ${user.bloodGroup}',
                  style: GoogleFonts.poppins(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showEditProfileDialog(context, context.read<HealthProvider>()),
            icon: const Icon(Icons.edit, color: AppTheme.primaryAccent),
          ),
        ],
      ),
    );
  }

  Widget _qrCard(BuildContext context, UserProfile user) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProfileQrScreen(
              fullName: user.name,
              abhaId: user.abhaId,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.medicalSurface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [AppTheme.softShadow],
        ),
        child: Row(
          children: [
            Container(
              width: 90,
              height: 90,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: '${user.name} | ${user.abhaId}',
                version: QrVersions.auto,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Health QR',
                    style: GoogleFonts.poppins(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap to open your QR profile screen',
                    style: GoogleFonts.poppins(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        color: AppTheme.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _menuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppTheme.medicalSurface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryAccent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: AppTheme.primaryAccent),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          color: AppTheme.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showEditProfileDialog(BuildContext context, HealthProvider provider) async {
    final user = provider.userProfile;
    final nameController = TextEditingController(text: user.name);
    final abhaController = TextEditingController(text: user.abhaId);
    final bloodGroupController = TextEditingController(text: user.bloodGroup);
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppTheme.medicalSurface,
              title: Text(
                'Edit Profile',
                style: GoogleFonts.poppins(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Full Name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: abhaController,
                      decoration: const InputDecoration(labelText: 'ABHA ID'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: bloodGroupController,
                      decoration: const InputDecoration(labelText: 'Blood Group'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          setState(() {
                            isSaving = true;
                          });
                          try {
                            await provider.updateProfileDetails(
                              name: nameController.text.trim(),
                              abhaId: abhaController.text.trim(),
                              bloodGroup: bloodGroupController.text.trim(),
                            );
                            if (!dialogContext.mounted) {
                              return;
                            }
                            Navigator.of(dialogContext).pop();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Profile updated successfully.')),
                              );
                            }
                          } catch (error) {
                            if (!dialogContext.mounted) {
                              return;
                            }
                            setState(() {
                              isSaving = false;
                            });
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Could not save profile: $error')),
                              );
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

  }

  Future<void> _showFamilyMembersSheet(BuildContext context, HealthProvider provider) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.medicalBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            final members = provider.userProfile.familyMembers;
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Family Members',
                        style: GoogleFonts.poppins(
                          color: AppTheme.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => _showFamilyMemberDialog(
                          context,
                          provider,
                          onSaved: () => setState(() {}),
                        ),
                        icon: const Icon(Icons.add_circle, color: AppTheme.primaryAccent),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (members.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'No family members added yet.',
                          style: GoogleFonts.poppins(color: AppTheme.textSecondary),
                        ),
                      ),
                    )
                  else
                    ...members.map(
                      (member) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: FamilyMemberCard(
                          name: member.name,
                          relationship: member.relationship,
                          healthStatus: member.healthStatus,
                          hasAccess: member.hasAccess,
                          onEdit: () => _showFamilyMemberDialog(
                            context,
                            provider,
                            member: member,
                            onSaved: () => setState(() {}),
                          ),
                          onDelete: () async {
                            await provider.removeFamilyMemberRecord(member.id);
                            setState(() {});
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showFamilyMemberDialog(
                        context,
                        provider,
                        onSaved: () => setState(() {}),
                      ),
                      icon: const Icon(Icons.person_add),
                      label: const Text('Add Family Member'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showFamilyMemberDialog(
    BuildContext context,
    HealthProvider provider, {
    FamilyMember? member,
    VoidCallback? onSaved,
  }) async {
    final nameController = TextEditingController(text: member?.name ?? '');
    final phoneController = TextEditingController(text: member?.phone ?? '');
    final relationshipController = TextEditingController(text: member?.relationship ?? '');
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppTheme.medicalSurface,
              title: Text(
                member == null ? 'Add Family Member' : 'Edit Family Member',
                style: GoogleFonts.poppins(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Phone Number'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: relationshipController,
                      decoration: const InputDecoration(labelText: 'Relationship'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final name = nameController.text.trim();
                          final phone = phoneController.text.trim();
                          final relationship = relationshipController.text.trim();
                          if (name.isEmpty || phone.isEmpty || relationship.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please fill all fields.')),
                            );
                            return;
                          }

                          setState(() {
                            isSaving = true;
                          });
                          try {
                            if (member == null) {
                              await provider.addFamilyMemberRecord(
                                name: name,
                                phone: phone,
                                relationship: relationship,
                              );
                            } else {
                              await provider.updateFamilyMemberRecord(
                                member.copyWith(
                                  name: name,
                                  phone: phone,
                                  relationship: relationship,
                                ),
                              );
                            }
                            if (!dialogContext.mounted) {
                              return;
                            }
                            Navigator.of(dialogContext).pop();
                            if (onSaved != null) {
                              onSaved();
                            }
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    member == null
                                        ? 'Family member added successfully.'
                                        : 'Family member updated successfully.',
                                  ),
                                ),
                              );
                            }
                          } catch (error) {
                            if (!dialogContext.mounted) {
                              return;
                            }
                            setState(() {
                              isSaving = false;
                            });
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Could not save family member: $error')),
                              );
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(member == null ? 'Add' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );

  }

  Future<void> _showHealthReportsSheet(BuildContext context, HealthProvider provider) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.medicalBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final reports = provider.healthReports;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Health Reports',
                style: GoogleFonts.poppins(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              if (reports.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'No health reports available yet.',
                    style: GoogleFonts.poppins(color: AppTheme.textSecondary),
                  ),
                )
              else
                ...reports.map(
                  (report) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.medicalSurface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report.title,
                            style: GoogleFonts.poppins(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            report.fileUrl,
                            style: GoogleFonts.poppins(
                              color: AppTheme.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showInfo(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.medicalSurface,
          title: Text(
            title,
            style: GoogleFonts.poppins(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            message,
            style: GoogleFonts.poppins(color: AppTheme.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
  }
}

class ProfileQrScreen extends StatelessWidget {
  const ProfileQrScreen({
    super.key,
    required this.fullName,
    required this.abhaId,
  });

  final String fullName;
  final String abhaId;

  @override
  Widget build(BuildContext context) {
    final qrData = '$fullName | $abhaId';

    return Scaffold(
      backgroundColor: AppTheme.medicalBg,
      appBar: AppBar(
        title: const Text('Health QR'),
        centerTitle: true,
        backgroundColor: AppTheme.medicalBg,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.medicalSurface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [AppTheme.softShadow],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 220,
                  height: 220,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  fullName,
                  style: GoogleFonts.poppins(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ABHA ID: $abhaId',
                  style: GoogleFonts.poppins(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: qrData));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('QR data copied.')),
                      );
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy QR Data'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
