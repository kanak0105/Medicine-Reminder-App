import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/medicine.dart';
import '../providers/auth_provider.dart';
import '../providers/medicine_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/gradient_button.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../utils/date_time_utils.dart';

class AddEditMedicineScreen extends StatefulWidget {
  const AddEditMedicineScreen({super.key});

  @override
  State<AddEditMedicineScreen> createState() => _AddEditMedicineScreenState();
}

class _AddEditMedicineScreenState extends State<AddEditMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _quantityController = TextEditingController();
  final _expiryController = TextEditingController();
  final _notesController = TextEditingController();
  final _reminderTimeController = TextEditingController();

  String _frequency = AppConstants.frequencyOptions[0];
  String _timing = AppConstants.timingOptions[0];
  bool _reminderEnabled = true;
  DateTime? _expiryDate;
  TimeOfDay? _reminderTime;

  bool _isEditMode = false;
  int? _medicineId;
  Medicine? _existingMedicine;
  bool _isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      _isEditMode = args['isEdit'] == true;
      _medicineId = args['medicineId'] as int?;
      if (_isEditMode && _medicineId != null && _existingMedicine == null) {
        _loadMedicine();
      }
    }
  }

  Future<void> _loadMedicine() async {
    final medProvider =
        Provider.of<MedicineProvider>(context, listen: false);
    final medicine = await medProvider.getMedicineById(_medicineId!);
    if (medicine != null && mounted) {
      setState(() {
        _existingMedicine = medicine;
        _nameController.text = medicine.name;
        _dosageController.text = medicine.dosage;
        _quantityController.text = medicine.quantity.toString();
        _frequency = medicine.frequency;
        _timing = medicine.timing;
        _reminderEnabled = medicine.reminderEnabled;
        _expiryDate = medicine.expiryDate;
        _expiryController.text = DateTimeUtils.formatDate(medicine.expiryDate);
        _notesController.text = medicine.notes;
      });

      // Load existing reminder time
      final reminders =
          await medProvider.getRemindersForMedicine(_medicineId!);
      if (reminders.isNotEmpty && mounted) {
        setState(() {
          _reminderTime =
              TimeOfDay(hour: reminders.first.hour, minute: reminders.first.minute);
          _reminderTimeController.text = reminders.first.getFormattedTime();
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _quantityController.dispose();
    _expiryController.dispose();
    _notesController.dispose();
    _reminderTimeController.dispose();
    super.dispose();
  }

  Future<void> _selectExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _expiryDate = picked;
        _expiryController.text = DateTimeUtils.formatDate(picked);
      });
    }
  }

  Future<void> _selectReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _reminderTime = picked;
        _reminderTimeController.text = DateTimeUtils.formatTime(
            picked.hour, picked.minute);
      });
    }
  }

  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) return;

    if (_expiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an expiry date'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_reminderEnabled && _reminderTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a reminder time'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final medProvider =
        Provider.of<MedicineProvider>(context, listen: false);

    final medicine = Medicine(
      id: _isEditMode ? _medicineId : null,
      name: _nameController.text.trim(),
      dosage: _dosageController.text.trim(),
      frequency: _frequency,
      timing: _timing,
      quantity: int.parse(_quantityController.text.trim()),
      expiryDate: _expiryDate!,
      notes: _notesController.text.trim(),
      reminderEnabled: _reminderEnabled,
      createdAt: _existingMedicine?.createdAt,
      updatedAt: DateTime.now(),
      userId: auth.userId,
      firebaseId: _existingMedicine?.firebaseId ?? '',
    );

    bool success;
    if (_isEditMode) {
      success = await medProvider.updateMedicine(
        medicine,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
      );
    } else {
      success = await medProvider.addMedicine(
        medicine,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
      );
    }

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              _isEditMode ? 'Medicine updated!' : 'Medicine added!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(medProvider.errorMessage ?? 'Operation failed'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Medicine' : 'Add Medicine'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Medicine Name
              CustomTextField(
                controller: _nameController,
                label: 'Medicine Name',
                hint: 'e.g., Paracetamol',
                prefixIcon: Icons.medication_outlined,
                validator: (v) =>
                    Validators.validateRequired(v, 'Medicine name'),
              ),
              const SizedBox(height: 16),

              // Dosage
              CustomTextField(
                controller: _dosageController,
                label: 'Dosage',
                hint: 'e.g., 500mg, 2 tablets',
                prefixIcon: Icons.science_outlined,
                validator: (v) => Validators.validateRequired(v, 'Dosage'),
              ),
              const SizedBox(height: 16),

              // Frequency Dropdown
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Frequency',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _frequency,
                    items: AppConstants.frequencyOptions
                        .map((f) => DropdownMenuItem(
                              value: f,
                              child: Text(f),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _frequency = v!),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.repeat,
                          color: AppColors.textTertiary, size: 20),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            const BorderSide(color: AppColors.divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            const BorderSide(color: AppColors.divider),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Timing Dropdown
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Timing',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _timing,
                    items: AppConstants.timingOptions
                        .map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(t),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _timing = v!),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.schedule,
                          color: AppColors.textTertiary, size: 20),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            const BorderSide(color: AppColors.divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            const BorderSide(color: AppColors.divider),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Quantity
              CustomTextField(
                controller: _quantityController,
                label: 'Quantity / Stock',
                hint: 'e.g., 30',
                prefixIcon: Icons.inventory_2_outlined,
                keyboardType: TextInputType.number,
                validator: (v) =>
                    Validators.validateNumber(v, 'Quantity'),
              ),
              const SizedBox(height: 16),

              // Expiry Date
              CustomTextField(
                controller: _expiryController,
                label: 'Expiry Date',
                hint: 'Tap to select date',
                prefixIcon: Icons.calendar_today_outlined,
                readOnly: true,
                onTap: _selectExpiryDate,
                validator: (v) =>
                    Validators.validateRequired(v, 'Expiry date'),
              ),
              const SizedBox(height: 16),

              // Notes
              CustomTextField(
                controller: _notesController,
                label: 'Notes (Optional)',
                hint: 'Add any additional notes...',
                prefixIcon: Icons.note_outlined,
                maxLines: 3,
              ),
              const SizedBox(height: 20),

              // Reminder Toggle
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardStroke),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.accentLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.alarm_rounded,
                          color: AppColors.accent, size: 22),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Enable Reminder',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Get notified when it\'s time',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _reminderEnabled,
                      onChanged: (v) =>
                          setState(() => _reminderEnabled = v),
                      activeTrackColor: AppColors.accent,
                    ),
                  ],
                ),
              ),

              // Reminder Time
              if (_reminderEnabled) ...[
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _reminderTimeController,
                  label: 'Reminder Time',
                  hint: 'Tap to select time',
                  prefixIcon: Icons.access_time_rounded,
                  readOnly: true,
                  onTap: _selectReminderTime,
                  validator: _reminderEnabled
                      ? (v) =>
                          Validators.validateRequired(v, 'Reminder time')
                      : null,
                ),
              ],

              const SizedBox(height: 32),

              // Save Button
              GradientButton(
                text: _isEditMode ? 'Update Medicine' : 'Save Medicine',
                isLoading: _isLoading,
                onPressed: _saveMedicine,
                icon: _isEditMode ? Icons.check_rounded : Icons.add_rounded,
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
