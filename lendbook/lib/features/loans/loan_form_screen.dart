import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/contact.dart';
import '../../core/navigation/app_navigation.dart';
import '../contacts/contact_form_screen.dart';
import '../../core/models/loan.dart';
import '../../core/utils/formatters.dart';
import '../contacts/bloc/contacts_bloc.dart';
import 'bloc/loans_bloc.dart';

class LoanFormScreen extends StatefulWidget {
  final Loan? loan;
  final String? initialContactId;

  const LoanFormScreen({super.key, this.loan, this.initialContactId});

  @override
  State<LoanFormScreen> createState() => _LoanFormScreenState();
}

class _LoanFormScreenState extends State<LoanFormScreen> {
  final _formKey = GlobalKey<FormState>();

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

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_dueDate.isBefore(_issueDate)) return;

    final bloc = context.read<LoansBloc>();
    final old = widget.loan;

    if (old == null) {
      bloc.add(
        LoanAdded(
          Loan(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            title: _titleController.text.trim(),
            category: _category,
            direction: _direction,
            contactId: _contactId!,
            issueDate: _issueDate,
            dueDate: _dueDate,
            reminder: _reminder,
            note: _noteController.text.trim(),
          ),
        ),
      );
    } else {
      bloc.add(
        LoanUpdated(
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
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final contactsState = context.watch<ContactsBloc>().state;
    final List<Contact> contacts = contactsState is ContactsLoaded
        ? ([...contactsState.contacts]
            ..sort((a, b) => a.name.compareTo(b.name)))
        : const <Contact>[];
    final dueError = _dueDate.isBefore(_issueDate)
        ? 'Не може бути раніше за дату видачі'
        : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(_isEditing ? 'Редагувати позику' : 'Нова позика'),
        actions: [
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
