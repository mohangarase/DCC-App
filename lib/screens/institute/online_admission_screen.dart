import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/modern_ui.dart';
import '../../models/institute_models.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class OnlineAdmissionScreen extends ConsumerStatefulWidget {
  final String? initialCourseId;
  final String? initialBatchId;
  final int initialTab;
  const OnlineAdmissionScreen({
    super.key,
    this.initialCourseId,
    this.initialBatchId,
    this.initialTab = 0,
  });

  @override
  ConsumerState<OnlineAdmissionScreen> createState() => _OnlineAdmissionScreenState();
}

class _OnlineAdmissionScreenState extends ConsumerState<OnlineAdmissionScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _fatherCtrl = TextEditingController();
  final _dobCtrl = TextEditingController(text: '2004-01-01');
  final _mobileCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _stateCtrl = TextEditingController(text: 'Madhya Pradesh');
  final _qualCtrl = TextEditingController(text: '12th Pass');

  final _trackAdmCtrl = TextEditingController();
  final _trackMobCtrl = TextEditingController();

  String _gender = 'Male';
  String? _selectedCourseId;
  String? _selectedBatchId;
  XFile? _photoFile;
  bool _submitting = false;
  AdmissionModel? _submitted;
  AdmissionModel? _tracked;
  String? _trackError;
  bool _tracking = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    _selectedCourseId = widget.initialCourseId;
    _selectedBatchId = widget.initialBatchId;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameCtrl.dispose();
    _fatherCtrl.dispose();
    _dobCtrl.dispose();
    _mobileCtrl.dispose();
    _addressCtrl.dispose();
    _districtCtrl.dispose();
    _stateCtrl.dispose();
    _qualCtrl.dispose();
    _trackAdmCtrl.dispose();
    _trackMobCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() => _photoFile = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCourseId == null || _selectedBatchId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select both a course and an open batch')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final bytes = _photoFile != null ? await _photoFile!.readAsBytes() : null;
      final res = await ref.read(apiServiceProvider).submitOnlineAdmission(
            fields: {
              'courseId': _selectedCourseId!,
              'batchId': _selectedBatchId!,
              'fullName': _nameCtrl.text.trim(),
              'fatherName': _fatherCtrl.text.trim(),
              'dob': _dobCtrl.text.trim(),
              'gender': _gender,
              'mobile': _mobileCtrl.text.trim(),
              'address': _addressCtrl.text.trim(),
              'state': _stateCtrl.text.trim(),
              'district': _districtCtrl.text.trim(),
              'qualification': _qualCtrl.text.trim(),
            },
            photoBytes: bytes,
            photoFilename: _photoFile?.name,
          );
      setState(() => _submitted = res);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _track() async {
    setState(() {
      _tracking = true;
      _trackError = null;
      _tracked = null;
    });
    try {
      final res = await ref.read(apiServiceProvider).trackAdmission(
            admissionNumber: _trackAdmCtrl.text.trim(),
            mobile: _trackMobCtrl.text.trim(),
          );
      setState(() => _tracked = res);
    } catch (e) {
      setState(() => _trackError = e.toString());
    } finally {
      if (mounted) setState(() => _tracking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final coursesAsync = ref.watch(publicCoursesProvider);
    final batchesAsync = _selectedCourseId != null
        ? ref.watch(publicBatchesProvider(_selectedCourseId))
        : const AsyncValue<List<BatchModel>>.data([]);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Online Admission'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Apply Online'),
            Tab(text: 'Track Status'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Apply
          _submitted != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.success,
                                size: 48,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Application Submitted!',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 8),
                            SoftPill(
                              text: 'Admission No: ${_submitted!.admissionNumber}',
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Save this number to track approval & portal activation.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              onPressed: () {
                                _trackAdmCtrl.text = _submitted!.admissionNumber;
                                _trackMobCtrl.text = _submitted!.mobile;
                                _tabController.animateTo(1);
                                _track();
                              },
                              icon: const Icon(Icons.track_changes_rounded),
                              label: const Text('Track Application Status'),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton(
                              onPressed: () => setState(() => _submitted = null),
                              child: const Text('Submit Another Form'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        coursesAsync.when(
                          loading: () => const LinearProgressIndicator(),
                          error: (e, _) => Text('Error loading courses: $e'),
                          data: (courses) {
                            if (courses.isNotEmpty &&
                                (_selectedCourseId == null ||
                                    !courses.any((c) => c.id == _selectedCourseId))) {
                              final firstId = courses.first.id;
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted && _selectedCourseId != firstId) {
                                  setState(() {
                                    _selectedCourseId = firstId;
                                    _selectedBatchId = null;
                                  });
                                }
                              });
                            }
                            final validCourseId = courses.any((c) => c.id == _selectedCourseId)
                                ? _selectedCourseId
                                : null;
                            return DropdownButtonFormField<String>(
                              key: ValueKey('course-field-${courses.length}'),
                              initialValue: validCourseId,
                              decoration: const InputDecoration(labelText: 'Select Course *'),
                              items: courses
                                  .map((c) => DropdownMenuItem(value: c.id, child: Text(c.title)))
                                  .toList(),
                              onChanged: (v) => setState(() {
                                _selectedCourseId = v;
                                _selectedBatchId = null;
                              }),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        batchesAsync.when(
                          loading: () => const LinearProgressIndicator(),
                          error: (e, _) => Text('Error loading batches: $e'),
                          data: (batches) {
                            final openBatches = batches.where((b) => b.availableSeats > 0).toList();
                            final validBatchId = openBatches.any((b) => b.id == _selectedBatchId)
                                ? _selectedBatchId
                                : (openBatches.isNotEmpty ? openBatches.first.id : null);
                            if (validBatchId != _selectedBatchId) {
                              _selectedBatchId = validBatchId;
                            }
                            return DropdownButtonFormField<String>(
                              key: ValueKey('batch-field-${_selectedCourseId ?? 'none'}-${openBatches.length}'),
                              initialValue: validBatchId,
                              decoration: const InputDecoration(labelText: 'Select Available Batch *'),
                              items: openBatches
                                  .map(
                                    (b) => DropdownMenuItem(
                                      value: b.id,
                                      child: Text('${b.name} (${b.availableSeats} seats)'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => setState(() => _selectedBatchId = v),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(labelText: 'Full Name *'),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _fatherCtrl,
                          decoration: const InputDecoration(labelText: 'Father Name *'),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _dobCtrl,
                                decoration: const InputDecoration(labelText: 'DOB (YYYY-MM-DD) *'),
                                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _gender,
                                decoration: const InputDecoration(labelText: 'Gender *'),
                                items: const ['Male', 'Female', 'Other']
                                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                                    .toList(),
                                onChanged: (v) => setState(() => _gender = v ?? 'Male'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _mobileCtrl,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          decoration: const InputDecoration(labelText: '10-Digit Mobile *'),
                          validator: (v) => v == null || !RegExp(r'^\d{10}$').hasMatch(v.trim())
                              ? 'Enter 10 digits'
                              : null,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _qualCtrl,
                          decoration: const InputDecoration(labelText: 'Qualification *'),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _districtCtrl,
                                decoration: const InputDecoration(labelText: 'District *'),
                                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _stateCtrl,
                                decoration: const InputDecoration(labelText: 'State *'),
                                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _addressCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(labelText: 'Full Address *'),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _pickPhoto,
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: Text(_photoFile == null ? 'Upload Passport Photo (Optional)' : _photoFile!.name),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton(
                          onPressed: _submitting ? null : _submit,
                          child: _submitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('Submit Online Admission'),
                        ),
                      ],
                    ),
                  ),

            // Tab 2: Track Application
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _trackAdmCtrl,
                  decoration: const InputDecoration(labelText: 'Admission Number (e.g. DCC-2026-...)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _trackMobCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Or Registered Mobile Number'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _tracking ? null : _track,
                  child: Text(_tracking ? 'Checking...' : 'Track Application Status'),
                ),
                if (_trackError != null) ...[
                  const SizedBox(height: 12),
                  Text(_trackError!, style: const TextStyle(color: AppColors.error)),
                ],
                if (_tracked != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _tracked!.admissionNumber,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text('Student: ${_tracked!.fullName}'),
                          Text('Course: ${_tracked!.courseTitle}'),
                          Text('Batch: ${_tracked!.batchName} (${_tracked!.batchTiming})'),
                          Text('Status: ${_tracked!.status.toUpperCase()}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          if (_tracked!.rollNumber.isNotEmpty)
                            Text('Roll Number: ${_tracked!.rollNumber}',
                                style: const TextStyle(
                                    color: AppColors.success, fontWeight: FontWeight.bold)),
                          if (_tracked!.remarks.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text('Remarks: ${_tracked!.remarks}',
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                          if (_tracked!.status == 'approved') ...[
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                                context,
                                AppRoutes.login,
                                (_) => false,
                              ),
                              icon: const Icon(Icons.login_rounded),
                              label: const Text('Login to Student Portal'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
    );
  }
}
