import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/core/utils/date_formatter.dart';
import 'package:fixcampus/core/utils/validators.dart';
import 'package:fixcampus/features/auth/models/app_user.dart';
import 'package:fixcampus/features/auth/providers/auth_provider.dart';

/// Full-screen Edit Biodata page with role-specific academic/staff fields.
class EditBiodataScreen extends StatefulWidget {
  const EditBiodataScreen({super.key});

  @override
  State<EditBiodataScreen> createState() => _EditBiodataScreenState();
}

class _EditBiodataScreenState extends State<EditBiodataScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _displayNameController;
  late final TextEditingController _birthPlaceController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  // Student fields
  late final TextEditingController _studentIdController;
  late final TextEditingController _facultyController;
  late final TextEditingController _studyProgramController;
  late final TextEditingController _entryYearController;

  // Lecturer / Admin fields
  late final TextEditingController _lecturerIdController;
  late final TextEditingController _employeeIdController;
  late final TextEditingController _positionController;
  late final TextEditingController _departmentController;

  DateTime? _birthDate;
  String? _gender;
  bool _hasChanges = false;
  bool _savedSuccessfully = false;

  static const _genderOptions = ['Laki-laki', 'Perempuan', 'Lainnya'];

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _displayNameController = TextEditingController(
      text: user?.displayName ?? '',
    );
    _birthPlaceController = TextEditingController(text: user?.birthPlace ?? '');
    _phoneController = TextEditingController(text: user?.phoneNumber ?? '');
    _addressController = TextEditingController(text: user?.address ?? '');

    _studentIdController = TextEditingController(text: user?.studentId ?? '');
    _facultyController = TextEditingController(text: user?.faculty ?? '');
    _studyProgramController = TextEditingController(
      text: user?.studyProgram ?? '',
    );
    _entryYearController = TextEditingController(
      text: user?.entryYear != null ? '${user!.entryYear}' : '',
    );

    _lecturerIdController = TextEditingController(text: user?.lecturerId ?? '');
    _employeeIdController = TextEditingController(text: user?.employeeId ?? '');
    _positionController = TextEditingController(text: user?.position ?? '');
    _departmentController = TextEditingController(text: user?.department ?? '');

    _birthDate = user?.birthDate;
    _gender = _genderOptions.contains(user?.gender) ? user?.gender : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _displayNameController.dispose();
    _birthPlaceController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _studentIdController.dispose();
    _facultyController.dispose();
    _studyProgramController.dispose();
    _entryYearController.dispose();
    _lecturerIdController.dispose();
    _employeeIdController.dispose();
    _positionController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initial = _birthDate ?? DateTime(now.year - 20, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1950),
      lastDate: now,
      helpText: 'Pilih Tanggal Lahir',
    );
    if (picked != null && mounted) {
      setState(() {
        _birthDate = picked;
        _hasChanges = true;
      });
    }
  }

  Future<bool> _confirmDiscard() async {
    if (_savedSuccessfully || !_hasChanges) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Buang perubahan biodata?'),
        content: const Text(
          'Perubahan yang belum disimpan akan hilang jika Anda keluar dari halaman ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Lanjut Mengisi'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Buang'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;

    final ok = await auth.updateBiodata(
      BiodataUpdate(
        name: _nameController.text,
        displayName: _displayNameController.text,
        birthPlace: _birthPlaceController.text,
        birthDate: _birthDate,
        gender: _gender,
        phoneNumber: _phoneController.text,
        address: _addressController.text,
        studentId: user.isStudent ? _studentIdController.text : null,
        lecturerId: user.isLecturer ? _lecturerIdController.text : null,
        faculty: user.isReporter ? _facultyController.text : null,
        studyProgram: user.isStudent ? _studyProgramController.text : null,
        entryYear: user.isStudent
            ? int.tryParse(_entryYearController.text.trim())
            : null,
        employeeId: user.isAdmin ? _employeeIdController.text : null,
        position: user.isAdmin ? _positionController.text : null,
        department: !user.isStudent ? _departmentController.text : null,
      ),
    );

    if (!mounted) return;
    if (ok) {
      setState(() => _savedSuccessfully = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Biodata berhasil diperbarui.')),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'Gagal menyimpan biodata. Coba lagi.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return PopScope(
      canPop: _savedSuccessfully || !_hasChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _confirmDiscard();
        if (shouldPop && mounted) {
          setState(() => _savedSuccessfully = true);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) Navigator.of(context).pop();
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit Biodata')),
        body: SafeArea(
          child: user == null
              ? const Center(child: Text('Sesi pengguna tidak ditemukan.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SectionHeader(title: 'Informasi Pribadi'),
                        const SizedBox(height: AppSpacing.sm),
                        TextFormField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => _markDirty(),
                          decoration: const InputDecoration(
                            labelText: 'Nama Lengkap *',
                            hintText: 'Contoh: Andi Pratama',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: Validators.name,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _displayNameController,
                          maxLength: 40,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => _markDirty(),
                          decoration: const InputDecoration(
                            labelText: 'Nama Panggilan / Tampilan',
                            hintText: 'Contoh: Andi',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _birthPlaceController,
                          maxLength: 60,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => _markDirty(),
                          decoration: const InputDecoration(
                            labelText: 'Tempat Lahir',
                            hintText: 'Contoh: Makassar',
                            prefixIcon: Icon(Icons.location_city_outlined),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        InkWell(
                          onTap: auth.isBusy ? null : _pickBirthDate,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusControl,
                          ),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Tanggal Lahir',
                              prefixIcon: const Icon(Icons.cake_outlined),
                              suffixIcon: _birthDate != null
                                  ? IconButton(
                                      tooltip: 'Hapus tanggal lahir',
                                      onPressed: auth.isBusy
                                          ? null
                                          : () => setState(() {
                                              _birthDate = null;
                                              _hasChanges = true;
                                            }),
                                      icon: const Icon(Icons.clear_rounded),
                                    )
                                  : const Icon(Icons.calendar_today_outlined),
                            ),
                            child: Text(
                              _birthDate != null
                                  ? DateFormatter.formatDateOnly(_birthDate)
                                  : 'Pilih tanggal lahir',
                              style: _birthDate != null
                                  ? textTheme.bodyLarge
                                  : textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        DropdownButtonFormField<String?>(
                          initialValue: _gender,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Jenis Kelamin (Opsional)',
                            prefixIcon: Icon(Icons.wc_rounded),
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('Tidak ditentukan'),
                            ),
                            for (final option in _genderOptions)
                              DropdownMenuItem<String?>(
                                value: option,
                                child: Text(option),
                              ),
                          ],
                          onChanged: auth.isBusy
                              ? null
                              : (value) => setState(() {
                                  _gender = value;
                                  _hasChanges = true;
                                }),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => _markDirty(),
                          decoration: const InputDecoration(
                            labelText: 'Nomor Telepon / WhatsApp',
                            hintText: 'Contoh: 081234567890',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: Validators.optionalPhone,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _addressController,
                          maxLength: 200,
                          minLines: 2,
                          maxLines: 3,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) => _markDirty(),
                          decoration: const InputDecoration(
                            labelText: 'Alamat Domisili (Opsional)',
                            hintText: 'Contoh: Jl. Perintis Kemerdekaan No. 10',
                            prefixIcon: Icon(Icons.home_outlined),
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _SectionHeader(
                          title: user.isAdmin
                              ? 'Informasi Kepegawaian'
                              : 'Informasi Akademik',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (user.isStudent) ...[
                          TextFormField(
                            controller: _studentIdController,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => _markDirty(),
                            decoration: const InputDecoration(
                              labelText: 'Nomor Induk Mahasiswa (NIM)',
                              hintText: 'Contoh: D121221001',
                              prefixIcon: Icon(Icons.numbers_rounded),
                            ),
                            validator: (v) =>
                                Validators.optionalAcademicId(v, label: 'NIM'),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _facultyController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => _markDirty(),
                            decoration: const InputDecoration(
                              labelText: 'Fakultas',
                              hintText: 'Contoh: Fakultas Teknik',
                              prefixIcon: Icon(Icons.account_balance_outlined),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _studyProgramController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => _markDirty(),
                            decoration: const InputDecoration(
                              labelText: 'Program Studi',
                              hintText: 'Contoh: Teknik Informatika',
                              prefixIcon: Icon(Icons.school_outlined),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _entryYearController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            onChanged: (_) => _markDirty(),
                            decoration: const InputDecoration(
                              labelText: 'Angkatan',
                              hintText: 'Contoh: 2022',
                              prefixIcon: Icon(Icons.calendar_month_outlined),
                            ),
                            validator: Validators.optionalEntryYear,
                          ),
                        ] else if (user.isLecturer) ...[
                          TextFormField(
                            controller: _lecturerIdController,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => _markDirty(),
                            decoration: const InputDecoration(
                              labelText: 'NIP / NIDN',
                              hintText: 'Contoh: 198508152010121001',
                              prefixIcon: Icon(Icons.numbers_rounded),
                            ),
                            validator: (v) => Validators.optionalAcademicId(
                              v,
                              label: 'NIP/NIDN',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _facultyController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => _markDirty(),
                            decoration: const InputDecoration(
                              labelText: 'Fakultas',
                              hintText: 'Contoh: Fakultas Teknik',
                              prefixIcon: Icon(Icons.account_balance_outlined),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _departmentController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            onChanged: (_) => _markDirty(),
                            decoration: const InputDecoration(
                              labelText: 'Departemen / Program Studi',
                              hintText: 'Contoh: Teknik Informatika',
                              prefixIcon: Icon(Icons.apartment_outlined),
                            ),
                          ),
                        ] else ...[
                          TextFormField(
                            controller: _employeeIdController,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => _markDirty(),
                            decoration: const InputDecoration(
                              labelText: 'NIP / ID Pegawai (Opsional)',
                              hintText: 'Contoh: 198801012015041001',
                              prefixIcon: Icon(Icons.numbers_rounded),
                            ),
                            validator: (v) =>
                                Validators.optionalAcademicId(v, label: 'NIP'),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _positionController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => _markDirty(),
                            decoration: const InputDecoration(
                              labelText: 'Jabatan',
                              hintText: 'Contoh: Koordinator Sarana Prasarana',
                              prefixIcon: Icon(Icons.work_outline_rounded),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _departmentController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            onChanged: (_) => _markDirty(),
                            decoration: const InputDecoration(
                              labelText: 'Unit Kerja / Divisi',
                              hintText: 'Contoh: Biro Sarana & Prasarana',
                              prefixIcon: Icon(Icons.apartment_outlined),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        const _SectionHeader(title: 'Informasi Akun'),
                        const SizedBox(height: AppSpacing.sm),
                        Card(
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.email_outlined),
                                title: const Text('Alamat Email'),
                                subtitle: Text(user.email),
                              ),
                              const Divider(),
                              ListTile(
                                leading: const Icon(
                                  Icons.calendar_today_outlined,
                                ),
                                title: const Text('Tanggal Bergabung'),
                                subtitle: Text(
                                  DateFormatter.format(user.createdAt),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        FilledButton.icon(
                          onPressed: auth.isBusy ? null : _save,
                          icon: auth.isBusy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_outlined),
                          label: const Text('Simpan Perubahan'),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    );
  }
}
