import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:jeev_pulse/theme/app_theme.dart';
import 'package:jeev_pulse/providers/health_provider.dart';
import 'package:jeev_pulse/screens/sos_alert_sent_screen.dart';

class SOSContactSelectionScreen extends StatefulWidget {
  const SOSContactSelectionScreen({Key? key}) : super(key: key);

  @override
  State<SOSContactSelectionScreen> createState() => _SOSContactSelectionScreenState();
}

class _SOSContactSelectionScreenState extends State<SOSContactSelectionScreen> {
  final Set<int> _selectedContacts = {};

  @override
  Widget build(BuildContext context) {
    return Consumer<HealthProvider>(
      builder: (context, healthProvider, _) {
        return Scaffold(
          backgroundColor: AppTheme.medicalBg,
          appBar: AppBar(
            title: const Text('Select Contacts'),
            centerTitle: true,
            backgroundColor: AppTheme.medicalBg,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Instructions
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.statusWarning.withOpacity(0.1),
                    border: Border.all(color: AppTheme.statusWarning),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info,
                        color: AppTheme.statusWarning,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Select contacts to alert. Your location and vitals will be shared.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Family Members
                Text(
                  'Family Members',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                ...healthProvider.userProfile.familyMembers.asMap().entries.map((entry) {
                  final index = entry.key;
                  final member = entry.value;
                  final isSelected = _selectedContacts.contains(index);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedContacts.remove(index);
                          } else {
                            _selectedContacts.add(index);
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryAccent.withOpacity(0.1)
                              : AppTheme.medicalElevated,
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryAccent
                                : AppTheme.medicalElevated,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: isSelected,
                              onChanged: (value) {
                                setState(() {
                                  if (value == true) {
                                    _selectedContacts.add(index);
                                  } else {
                                    _selectedContacts.remove(index);
                                  }
                                });
                              },
                              activeColor: AppTheme.primaryAccent,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    member.name,
                                    style: Theme.of(context).textTheme.headlineSmall,
                                  ),
                                  Text(
                                    '${member.relationship} • ${member.phone}',
                                    style: Theme.of(context).textTheme.labelMedium,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isSelected ? Icons.check_circle : Icons.circle_outlined,
                              color: isSelected
                                  ? AppTheme.primaryAccent
                                  : AppTheme.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
                const SizedBox(height: 24),

                // Your Doctor
                Text(
                  'Your Doctor',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                if (healthProvider.getYourDoctor() != null) ...[
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        if (_selectedContacts.contains('doctor')) {
                          _selectedContacts.remove('doctor');
                        } else {
                          _selectedContacts.add(999); // Just a marker
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _selectedContacts.contains(999)
                            ? AppTheme.primaryAccent.withOpacity(0.1)
                            : AppTheme.medicalElevated,
                        border: Border.all(
                          color: _selectedContacts.contains(999)
                              ? AppTheme.primaryAccent
                              : AppTheme.medicalElevated,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: _selectedContacts.contains(999),
                            onChanged: (value) {
                              setState(() {
                                if (value == true) {
                                  _selectedContacts.add(999);
                                } else {
                                  _selectedContacts.remove(999);
                                }
                              });
                            },
                            activeColor: AppTheme.primaryAccent,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  healthProvider.getYourDoctor()!.name,
                                  style: Theme.of(context).textTheme.headlineSmall,
                                ),
                                Text(
                                  '${healthProvider.getYourDoctor()!.specialization} • ${healthProvider.getYourDoctor()!.phone}',
                                  style: Theme.of(context).textTheme.labelMedium,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            _selectedContacts.contains(999)
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            color: _selectedContacts.contains(999)
                                ? AppTheme.primaryAccent
                                : AppTheme.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  Text(
                    'No doctor assigned',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: 32),

                // Send Alert Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedContacts.isNotEmpty
                        ? () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SOSAlertSentScreen(),
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      'Send Alert (${_selectedContacts.length} contacts)',
                      style: const TextStyle(color: Colors.black, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.textSecondary),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}
