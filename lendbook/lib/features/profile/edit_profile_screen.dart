import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/repositories/auth_repository.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_layout.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/user_avatar.dart';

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
  final _auth = AuthRepository();
  late final TextEditingController _nameController;
  late final TextEditingController _photoController;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final user = _auth.currentUser;
    _nameController = TextEditingController(text: user?.displayName ?? '');
    _photoController = TextEditingController(text: user?.photoURL ?? '');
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await _auth.updateProfile(
        name: _nameController.text,
        photoUrl: _photoController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Профіль оновлено')),
      );
      Navigator.of(context).pop();
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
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
                  onTap: _loading ? null : () => _photoController.text = url,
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
                  enabled: !_loading,
                ),
                const SizedBox(height: AppSpacing.medium),
                AppTextField(
                  label: 'Власне посилання на фото (https://…)',
                  icon: Icons.link,
                  keyboardType: TextInputType.url,
                  controller: _photoController,
                  validator: Validators.httpsUrl,
                  enabled: !_loading,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.large),
          PrimaryButton(
            label: 'Зберегти',
            isLoading: _loading,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}