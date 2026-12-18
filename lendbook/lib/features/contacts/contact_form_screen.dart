import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/contact.dart';
import '../../core/repositories/contact_repository.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import 'bloc/contact_form_bloc.dart';


class ContactFormScreen extends StatelessWidget {
  final Contact? contact;

  const ContactFormScreen({super.key, this.contact});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ContactFormBloc(context.read<ContactRepository>()),
      child: _ContactFormView(contact: contact),
    );
  }
}

class _ContactFormView extends StatefulWidget {
  final Contact? contact;

  const _ContactFormView({this.contact});

  @override
  State<_ContactFormView> createState() => _ContactFormViewState();
}

class _ContactFormViewState extends State<_ContactFormView> {
  final _formKey = GlobalKey<FormState>();

  late final _nameController =
      TextEditingController(text: widget.contact?.name ?? '');
  late final _phoneController =
      TextEditingController(text: widget.contact?.phone ?? '');
  late final _emailController =
      TextEditingController(text: widget.contact?.email ?? '');
  late final _noteController =
      TextEditingController(text: widget.contact?.note ?? '');

  bool get _isEditing => widget.contact != null;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null; // телефон необов'язковий
    final digits = text.replaceAll(RegExp(r'\D'), '');
    return digits.length < 7 ? 'Номер занадто короткий' : null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null; // необов'язковий
    return Validators.email(value);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final bloc = context.read<ContactFormBloc>();
    final old = widget.contact;
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final note = _noteController.text.trim();

    if (old == null) {
      // id порожній — Firestore згенерує його сам.
      bloc.add(
        ContactCreateRequested(
          Contact(id: '', name: name, phone: phone, email: email, note: note),
        ),
      );
    } else {
      bloc.add(
        ContactUpdateRequested(
          old.copyWith(name: name, phone: phone, email: email, note: note),
        ),
      );
    }
  }

  /// Реакція на результат збереження: закрити екран або показати помилку.
  void _onStateChanged(BuildContext context, ContactFormState state) {
    final messenger = ScaffoldMessenger.of(context);
    if (state is ContactFormSuccess) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(state.isNew ? 'Контакт додано' : 'Контакт оновлено'),
          ),
        );
      Navigator.of(context).pop();
    } else if (state is ContactFormFailure) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.select(
      (ContactFormBloc bloc) => bloc.state is ContactFormSaving,
    );

    return BlocListener<ContactFormBloc, ContactFormState>(
      listener: _onStateChanged,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(_isEditing ? 'Редагувати контакт' : 'Новий контакт'),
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
                  AppTextField(
                    label: "Ім'я та прізвище *",
                    icon: Icons.person_outline,
                    controller: _nameController,
                    validator: Validators.name,
                    enabled: !saving,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  AppTextField(
                    label: 'Телефон',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    controller: _phoneController,
                    validator: _validatePhone,
                    enabled: !saving,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  AppTextField(
                    label: 'Email',
                    icon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    controller: _emailController,
                    validator: _validateEmail,
                    enabled: !saving,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  AppTextField(
                    label: 'Примітка',
                    icon: Icons.notes,
                    controller: _noteController,
                    enabled: !saving,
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