import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/contact.dart';
import '../../core/models/loan.dart';
import '../../core/navigation/app_navigation.dart';
import '../../core/repositories/loan_repository.dart';
import '../../core/repositories/storage_repository.dart';
import '../../core/utils/formatters.dart';
import '../contacts/bloc/contacts_bloc.dart';
import '../contacts/contact_form_screen.dart';
import 'bloc/loan_form_bloc.dart';


class LoanFormScreen extends StatelessWidget {
  final Loan? loan;
  final String? initialContactId;

  const LoanFormScreen({super.key, this.loan, this.initialContactId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoanFormBloc(
        context.read<LoanRepository>(),
        context.read<StorageRepository>(),
      ),
      child: _LoanFormView(loan: loan, initialContactId: initialContactId),
    );
  }
}

class _LoanFormView extends StatefulWidget {
  final Loan? loan;
  final String? initialContactId;

  const _LoanFormView({this.loan, this.initialContactId});

  @override
  State<_LoanFormView> createState() => _LoanFormViewState();
}

class _LoanFormViewState extends State<_LoanFormView> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final _titleController = TextEditingController(
    text: widget.loan?.title ?? '',
  );
  late final _noteController = TextEditingController(
    text: widget.loan?.note ?? '',
  );

  late LoanDirection _direction = widget.loan?.direction ?? LoanDirection.lent;
  late LoanCategory _category = widget.loan?.category ?? LoanCategory.other;
  late ReminderOption _reminder =
      widget.loan?.reminder ?? ReminderOption.dayBefore;
  late String? _contactId = widget.loan?.contactId ?? widget.initialContactId;
  late DateTime _issueDate = widget.loan?.issueDate ?? dateOnly(DateTime.now());
  late DateTime _dueDate = widget.loan?.dueDate ?? _defaultDueDate();

  LoanPhoto? _photo;

  bool get _isEditing => widget.loan != null;

  static DateTime _defaultDueDate() {
    final t = DateTime.now();
    return DateTime(t.year, t.month, t.day + 14);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isDue}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isDue ? _dueDate : _issueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: isDue ? 'Оберіть дату повернення' : 'Оберіть дату видачі',
    );
    if (picked == null) return;
    setState(() {
      if (isDue) {
        _dueDate = picked;
      } else {
        _issueDate = picked;
      }
    });
  }


  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1280, 
        imageQuality: 80,
      );
      if (file == null) return; 

      final bytes = await file.readAsBytes();
      final dot = file.name.lastIndexOf('.');
      final extension = dot == -1 ? 'jpg' : file.name.substring(dot + 1);

      setState(() => _photo = LoanPhoto(bytes: bytes, extension: extension));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не вдалося отримати фото')),
      );
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_dueDate.isBefore(_issueDate)) return;

    final bloc = context.read<LoanFormBloc>();
    final old = widget.loan;

    if (old == null) {
      bloc.add(
        LoanCreateRequested(
          Loan(
            id: '', // Firestore згенерує id сам
            title: _titleController.text.trim(),
            category: _category,
            direction: _direction,
            contactId: _contactId!,
            issueDate: _issueDate,
            dueDate: _dueDate,
            reminder: _reminder,
            note: _noteController.text.trim(),
          ),
          photo: _photo,
        ),
      );
    } else {
      bloc.add(
        LoanUpdateRequested(
          old.copyWith(
            title: _titleController.text.trim(),
            category: _category,
            direction: _direction,
            contactId: _contactId,
            issueDate: _issueDate,
            dueDate: _dueDate,
            reminder: _reminder,
            note: _noteController.text.trim(),
          ),
          photo: _photo,
        ),
      );
    }
  }

  /// Реакція на результат збереження: закрити екран або показати помилку.
  void _onStateChanged(BuildContext context, LoanFormState state) {
    final messenger = ScaffoldMessenger.of(context);
    if (state is LoanFormSuccess) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(state.isNew ? 'Позику додано' : 'Позику оновлено'),
          ),
        );
      Navigator.of(context).pop();
    } else if (state is LoanFormFailure) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  /// Блок із фото речі: нове фото, збережене фото або заглушка.
  Widget _buildPhoto(BuildContext context, {required bool enabled}) {
    final scheme = Theme.of(context).colorScheme;
    final savedUrl = widget.loan?.photoUrl;

    final placeholder = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_a_photo_outlined, size: 40, color: scheme.outline),
        const SizedBox(height: AppSpacing.small),
        Text('Фото речі', style: TextStyle(color: scheme.outline)),
      ],
    );

    final Widget image;
    if (_photo != null) {
      image = Image.memory(_photo!.bytes, fit: BoxFit.cover);
    } else if (savedUrl != null && savedUrl.isNotEmpty) {
      image = Image.network(
        savedUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : const Center(child: CircularProgressIndicator()),
        errorBuilder: (context, error, stackTrace) => placeholder,
      );
    } else {
      image = placeholder;
    }

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 180,
            width: double.infinity,
            color: scheme.surfaceContainerHighest,
            child: image,
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed:
                    enabled ? () => _pickPhoto(ImageSource.gallery) : null,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Галерея'),
              ),
            ),
            if (!kIsWeb) ...[
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      enabled ? () => _pickPhoto(ImageSource.camera) : null,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Камера'),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.select(
      (LoanFormBloc bloc) => bloc.state is LoanFormSaving,
    );
    final contactsState = context.watch<ContactsBloc>().state;
    final List<Contact> contacts = contactsState is ContactsLoaded
        ? ([...contactsState.contacts]
            ..sort((a, b) => a.name.compareTo(b.name)))
        : const <Contact>[];
    final dueError = _dueDate.isBefore(_issueDate)
        ? 'Не може бути раніше за дату видачі'
        : null;

    return BlocListener<LoanFormBloc, LoanFormState>(
      listener: _onStateChanged,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(_isEditing ? 'Редагувати позику' : 'Нова позика'),
          actions: [
            if (saving)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.medium),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              TextButton(onPressed: _save, child: const Text('Зберегти')),
            const SizedBox(width: AppSpacing.small),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.medium),
                children: [
                  _buildPhoto(context, enabled: !saving),
                  const SizedBox(height: AppSpacing.medium),
                  SegmentedButton<LoanDirection>(
                    expandedInsets: EdgeInsets.zero,
                    segments: const [
                      ButtonSegment(
                        value: LoanDirection.lent,
                        label: Text('Я позичаю'),
                      ),
                      ButtonSegment(
                        value: LoanDirection.borrowed,
                        label: Text('Мені позичають'),
                      ),
                    ],
                    selected: {_direction},
                    onSelectionChanged: (set) =>
                        setState(() => _direction = set.first),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  TextFormField(
                    controller: _titleController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Назва речі *',
                      prefixIcon: Icon(Icons.inventory_2_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => (value == null || value.trim().isEmpty)
                        ? 'Введіть назву речі'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  DropdownButtonFormField<LoanCategory>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Категорія',
                      prefixIcon: Icon(Icons.label_outline),
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final c in LoanCategory.values)
                        DropdownMenuItem(value: c, child: Text(c.label)),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _category = value);
                    },
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () =>
                          openScreen(context, const ContactFormScreen()),
                      icon: const Icon(Icons.person_add_alt),
                      label: const Text('Новий контакт'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  DropdownButtonFormField<String>(
                    initialValue: _contactId,
                    decoration: InputDecoration(
                      labelText: _direction == LoanDirection.lent
                          ? 'Кому *'
                          : 'Від кого *',
                      helperText: 'Оберіть контакт зі списку',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (final c in contacts)
                        DropdownMenuItem<String>(
                          value: c.id,
                          child: Text(c.name),
                        ),
                    ],
                    validator: (value) =>
                        value == null ? 'Оберіть контакт' : null,
                    onChanged: (value) => setState(() => _contactId = value),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  Row(
                    children: [
                      Expanded(
                        child: _DateField(
                          label: 'Дата видачі',
                          date: _issueDate,
                          onTap: () => _pickDate(isDue: false),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.small),
                      Expanded(
                        child: _DateField(
                          label: 'Повернути до',
                          date: _dueDate,
                          errorText: dueError,
                          onTap: () => _pickDate(isDue: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  DropdownButtonFormField<ReminderOption>(
                    initialValue: _reminder,
                    decoration: const InputDecoration(
                      labelText: 'Нагадування',
                      prefixIcon: Icon(Icons.notifications_none),
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final r in ReminderOption.values)
                        DropdownMenuItem(value: r, child: Text(r.label)),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _reminder = value);
                    },
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  TextFormField(
                    controller: _noteController,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Нотатка',
                      prefixIcon: Icon(Icons.notes),
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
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

class _DateField extends StatelessWidget {
  final String label;
  final DateTime date;
  final String? errorText;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.date,
    required this.onTap,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          errorMaxLines: 2,
          suffixIcon: const Icon(Icons.calendar_today_outlined),
          border: const OutlineInputBorder(),
        ),
        child: Text(formatDate(date)),
      ),
    );
  }
}