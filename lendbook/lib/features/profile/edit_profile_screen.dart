import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_layout.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/user_avatar.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; 
import '../profile/bloc/profile_bloc.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}
class _EditProfileScreenState extends State<EditProfileScreen> {
  static const _presetPhotos = <String>[
    'https://images.pexels.com/photos/40249485/pexels-photo-40249485.jpeg?auto=compress&w=1260&h=750&dpr=1',
  ];
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _photoController;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileBloc>().state;
    _nameController = TextEditingController(text: profile.name);
    _photoController = TextEditingController(text: profile.photoUrl ?? '');
    _photoController.addListener(() => setState(() {}));
    _nameController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _photoController.dispose();
    super.dispose();
  }

  String? get _previewUrl {
    final text = _photoController.text.trim();
    if (text.isEmpty || Validators.httpsUrl(text) != null) return null;
    return text;
  }

   void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ProfileBloc>().add(
      ProfileSaved(
        name: _nameController.text,
        photoUrl: _photoController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.select(
      (ProfileBloc bloc) => bloc.state.status == ProfileStatus.saving,
    );
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BlocListener<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          (current.status == ProfileStatus.saved ||
              current.status == ProfileStatus.failure),
      listener: (context, state) {
        final saved = state.status == ProfileStatus.saved;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                saved
                    ? 'Профіль оновлено'
                    : state.error ?? 'Не вдалося зберегти профіль',
              ),
            ),
          );
        if (saved) Navigator.of(context).pop();
      },
        child: Scaffold(
        appBar: AppBar(title: const Text('Редагування профілю')),
        body: FormLayout(
          children: [
            Center(
              child: UserAvatar(
                photoUrl: _previewUrl,
                name: _nameController.text,
                radius: 52,
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'Оберіть фото',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.small),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.small,
              children: [
                for (final url in _presetPhotos)
                  GestureDetector(
                    onTap: saving ? null : () => _photoController.text = url,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _photoController.text.trim() == url
                              ? scheme.primary
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: UserAvatar(photoUrl: url, name: '', radius: 26),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.large),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: "Ім'я",
                    icon: Icons.person_outline,
                    controller: _nameController,
                    validator: Validators.name,
                    enabled: !saving,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  AppTextField(
                    label: 'Власне посилання на фото (https://…)',
                    icon: Icons.link,
                    keyboardType: TextInputType.url,
                    controller: _photoController,
                    validator: Validators.httpsUrl,
                    enabled: !saving,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.large),
            PrimaryButton(
              label: 'Зберегти',
              isLoading: saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}