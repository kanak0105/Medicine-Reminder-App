import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/medicine.dart';
import '../models/reminder.dart';
import '../providers/auth_provider.dart';
import '../providers/medicine_provider.dart';
import '../theme/app_colors.dart';
import '../utils/date_time_utils.dart';
import '../widgets/reminder_card.dart';

class MedicineDetailScreen extends StatefulWidget {
  const MedicineDetailScreen({super.key});

  @override
  State<MedicineDetailScreen> createState() => _MedicineDetailScreenState();
}

class _MedicineDetailScreenState extends State<MedicineDetailScreen> {
  Medicine? _medicine;
  List<Reminder> _reminders = [];
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final medicineId = ModalRoute.of(context)?.settings.arguments as int?;
    if (medicineId != null && _medicine == null) {
      _loadMedicine(medicineId);
    }
  }

  Future<void> _loadMedicine(int id) async {
    final medProvider =
        Provider.of<MedicineProvider>(context, listen: false);
    final medicine = await medProvider.getMedicineById(id);
    final reminders = await medProvider.getRemindersForMedicine(id);

    if (mounted) {
      setState(() {
        _medicine = medicine;
        _reminders = reminders;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicine Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_medicine != null) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/add-medicine',
                  arguments: {
                    'medicineId': _medicine!.id,
                    'isEdit': true,
                  },
                ).then((_) => _loadMedicine(_medicine!.id!));
              },
              tooltip: 'Edit',
            ),
            IconButton(
              icon:
                  const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () => _confirmDelete(context, auth.userId),
              tooltip: 'Delete',
            ),
          ],
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _medicine == null
              ? const Center(child: Text('Medicine not found'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.medication_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _medicine!.name,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_medicine!.dosage} • ${_medicine!.frequency}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Info cards
                      _buildInfoTile(
                        icon: Icons.science_outlined,
                        label: 'Dosage',
                        value: _medicine!.dosage,
                      ),
                      _buildInfoTile(
                        icon: Icons.repeat_rounded,
                        label: 'Frequency',
                        value: _medicine!.frequency,
                      ),
                      _buildInfoTile(
                        icon: Icons.schedule_rounded,
                        label: 'Timing',
                        value: _medicine!.timing,
                      ),
                      _buildInfoTile(
                        icon: Icons.inventory_2_outlined,
                        label: 'Stock / Quantity',
                        value:
                            '${_medicine!.quantity} units (~${_medicine!.predictDaysUntilStockOut()} days left)',
                        valueColor: _medicine!.isLowStock()
                            ? AppColors.error
                            : null,
                      ),
                      _buildInfoTile(
                        icon: Icons.calendar_today_outlined,
                        label: 'Expiry Date',
                        value: _medicine!.isExpired()
                            ? 'EXPIRED - ${DateTimeUtils.formatDate(_medicine!.expiryDate)}'
                            : DateTimeUtils.formatDate(
                                _medicine!.expiryDate),
                        valueColor: _medicine!.isExpired()
                            ? AppColors.error
                            : _medicine!.isExpiringSoon()
                                ? AppColors.warning
                                : null,
                      ),
                      _buildInfoTile(
                        icon: Icons.note_outlined,
                        label: 'Notes',
                        value: _medicine!.notes.isEmpty
                            ? 'No notes added'
                            : _medicine!.notes,
                        valueColor: _medicine!.notes.isEmpty
                            ? AppColors.textTertiary
                            : null,
                      ),

                      const SizedBox(height: 24),

                      // Reminders Section
                      const Text(
                        'Reminders',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (_reminders.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundSecondary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Center(
                            child: Text(
                              'No reminders set for this medicine',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        )
                      else
                        ..._reminders.map(
                          (reminder) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: ReminderCard(
                              reminder: reminder,
                              onDelete: () => _confirmDeleteReminder(
                                context,
                                reminder.id!,
                                auth.userId,
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 32),

                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  '/add-medicine',
                                  arguments: {
                                    'medicineId': _medicine!.id,
                                    'isEdit': true,
                                  },
                                ).then((_) => _loadMedicine(_medicine!.id!));
                              },
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Edit'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(
                                    color: AppColors.primary),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _confirmDelete(context, auth.userId),
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Delete'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.error,
                                side:
                                    const BorderSide(color: AppColors.error),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardStroke),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    color: valueColor ?? AppColors.textPrimary,
                    fontWeight: valueColor != null
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Medicine'),
        content: const Text(
            'Are you sure? This will also remove all associated reminders and cancel scheduled alarms.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success =
                  await Provider.of<MedicineProvider>(context, listen: false)
                      .deleteMedicine(_medicine!.id!, userId);
              if (success && context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Delete',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteReminder(
      BuildContext context, int reminderId, String userId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Reminder'),
        content: const Text('Are you sure you want to delete this reminder?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await Provider.of<MedicineProvider>(context, listen: false)
                  .deleteReminder(reminderId, userId);
              if (mounted) {
                _loadMedicine(_medicine!.id!);
              }
            },
            child: const Text('Delete',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
