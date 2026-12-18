import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/contact.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import 'bloc/contacts_bloc.dart';

class ContactFormScreen extends StatefulWidget {
  final Contact? contact;

  const ContactFormScreen({super.key, this.contact});

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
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

    final bloc = context.read<ContactsBloc>();
    final old = widget.contact;
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final note = _noteController.text.trim();

    if (old == null) {
      bloc.add(
        ContactAdded(
          Contact(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: name,
            phone: phone,
            email: email,
            note: note,
          ),
        ),
      );
    } else {
      bloc.add(
        ContactUpdated(
          old.copyWith(name: name, phone: phone, email: email, note: note),
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(_isEditing ? 'Редагувати контакт' : 'Новий контакт'),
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
                AppTextField(
                  label: "Ім'я та прізвище *",
                  icon: Icons.person_outline,
                  controller: _nameController,
                  validator: Validators.name,
                ),
                const SizedBox(height: AppSpacing.medium),
                AppTextField(
                  label: 'Телефон',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  controller: _phoneController,
                  validator: _validatePhone,
                ),
                const SizedBox(height: AppSpacing.medium),
                AppTextField(
                  label: 'Email',
                  icon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                  validator: _validateEmail,
                ),
                const SizedBox(height: AppSpacing.medium),
                AppTextField(
                  label: 'Примітка',
                  icon: Icons.notes,
                  controller: _noteController,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}