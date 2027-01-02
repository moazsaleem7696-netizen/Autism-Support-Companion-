import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/services/supabase_sync_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/stitch_components.dart';
import 'child_visual_login_screen.dart';

/// Screen 2: Caregiver Registration (UC-01 — registers on child's behalf)
class CaregiverRegistrationScreen extends StatefulWidget {
  const CaregiverRegistrationScreen({super.key});

  @override
  State<CaregiverRegistrationScreen> createState() =>
      _CaregiverRegistrationScreenState();
}

class _CaregiverRegistrationScreenState
    extends State<CaregiverRegistrationScreen> {
  // In cloud mode start empty so one family's details are never prefilled for
  // another user. Offline demo mode keeps sample values for quick preview.
  final _guardianCtrl = TextEditingController(
    text: SupabaseSyncService.instance.isReady ? '' : 'Elena Carter',
  );
  final _emailCtrl = TextEditingController(
    text: SupabaseSyncService.instance.isReady ? '' : 'elena.carter@family.org',
  );
  final _passwordCtrl = TextEditingController(
    text: SupabaseSyncService.instance.isReady ? '' : 'CalmMorning2026',
  );
  final _phoneCtrl = TextEditingController(
    text: SupabaseSyncService.instance.isReady ? '' : '(555) 234-8910',
  );
  final _addressCtrl = TextEditingController();
  final _childNameCtrl = TextEditingController(
    text: SupabaseSyncService.instance.isReady ? '' : 'Leo',
  );
  final _ageCtrl = TextEditingController(
    text: SupabaseSyncService.instance.isReady ? '' : '7',
  );
  String _selectedAvatar = 'bear';
  String? _childPhotoPath;
  bool _onBehalf = true;
  bool _submitting = false;
  String? _error;

  static const _avatars = [
    (key: 'bear', label: 'Bear'),
    (key: 'star', label: 'Star'),
    (key: 'train', label: 'Train'),
    (key: 'flower', label: 'Flower'),
  ];

  @override
  void dispose() {
    _guardianCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _childNameCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickChildPhoto() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file != null && mounted) {
        setState(() => _childPhotoPath = file.path);
      }
    } catch (_) {}
  }

  Future<void> _submit() async {
    if (_emailCtrl.text.trim().isEmpty || _passwordCtrl.text.length < 6) {
      setState(() => _error = 'Please enter a valid email and 6+ character password.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final err = await context.read<AppState>().registerFamily(
          guardianName: _guardianCtrl.text,
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
          childName: _childNameCtrl.text,
          childAge: int.tryParse(_ageCtrl.text) ?? 7,
          avatarKey: _selectedAvatar,
          avatarPath: _childPhotoPath,
          phone: _phoneCtrl.text,
          address: _addressCtrl.text,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (err != null) {
      setState(() => _error = err);
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Create Family Account')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Set up caregiver and child profiles',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  if (_error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _error!,
                        style: textTheme.bodyMedium?.copyWith(color: AppColors.errorSoft),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _guardianCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Guardian Name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passwordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Emergency Contact Phone',
                      prefixIcon: Icon(Icons.call_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _addressCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Home Address (Optional)',
                      prefixIcon: Icon(Icons.home_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _childNameCtrl,
                          decoration: const InputDecoration(labelText: 'Child Name'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _ageCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Age'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Choose Child Avatar', style: textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Row(
                    children: _avatars.map((a) {
                      final selected = _selectedAvatar == a.key;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: InkWell(
                            onTap: () => setState(() => _selectedAvatar = a.key),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primaryContainer
                                    : AppColors.paperWhite,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.lightPrimary
                                      : AppColors.outlineVariant,
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  ChildAvatarView(
                                    avatarKey: a.key,
                                    avatarPath: a.key == 'bear'
                                        ? 'assets/images/avatar_bear.png'
                                        : null,
                                    size: 42,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(a.label, style: textTheme.labelSmall),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _pickChildPhoto,
                    icon: const Icon(Icons.add_a_photo_outlined),
                    label: Text(
                      _childPhotoPath != null && !kIsWeb && File(_childPhotoPath!).existsSync()
                          ? 'Child Photo Selected ✓'
                          : 'Upload Child Photo (Optional)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    value: _onBehalf,
                    onChanged: (v) => setState(() => _onBehalf = v ?? true),
                    title: const Text('I am registering on behalf of my child'),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _submitting ? null : _submit,
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Text(_submitting ? 'Creating...' : 'Create Family Account'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const CaregiverLoginScreen(),
                      ),
                    ),
                    child: const Text('Already registered? Log in'),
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

/// Screen 3: Caregiver Login (UC-02)
class CaregiverLoginScreen extends StatefulWidget {
  const CaregiverLoginScreen({super.key});

  @override
  State<CaregiverLoginScreen> createState() => _CaregiverLoginScreenState();
}

class _CaregiverLoginScreenState extends State<CaregiverLoginScreen> {
  final _emailCtrl = TextEditingController(
    text: SupabaseSyncService.instance.isReady ? '' : 'elena.carter@family.org',
  );
  final _passwordCtrl = TextEditingController(
    text: SupabaseSyncService.instance.isReady ? '' : 'CalmMorning2026',
  );
  bool _obscure = true;
  bool _rememberMe = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_emailCtrl.text.trim().isEmpty || _passwordCtrl.text.isEmpty) {
      setState(() => _error = 'Please enter both email and password.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await context.read<AppState>().signInCaregiver(
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
          rememberMe: _rememberMe,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      setState(() => _error = err);
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Caregiver Sign In')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StitchCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.shield_outlined,
                                color: AppColors.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Guardian & Therapist', style: textTheme.titleLarge),
                                  Text(
                                    'Family Support Circle',
                                    style: textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        if (_error != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.errorContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _error!,
                              style: textTheme.bodyMedium?.copyWith(color: AppColors.errorSoft),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email or Username',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _passwordCtrl,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          runSpacing: 4,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Checkbox(
                                  value: _rememberMe,
                                  onChanged: (v) => setState(() => _rememberMe = v ?? true),
                                ),
                                Text('Remember me', style: textTheme.labelMedium),
                              ],
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const PasswordRecoveryScreen(),
                                ),
                              ),
                              child: const Text('Forgot Password?'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _loading ? null : _signIn,
                          icon: const Icon(Icons.login_rounded),
                          label: Text(_loading ? 'Signing In...' : 'Sign In as Caregiver'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const ChildVisualLoginScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.category_outlined),
                    label: const Text('Switch to Picture / Icon Login for Child'),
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

/// Screen 5: Password Recovery (UC-01 alternative path)
class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  final _emailCtrl = TextEditingController(
    text: SupabaseSyncService.instance.isReady ? '' : 'elena.carter@family.org',
  );
  bool _sent = false;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendReset() async {
    setState(() {
      _sending = true;
      _error = null;
      _sent = false;
    });
    final err = await context.read<AppState>().sendPasswordReset(_emailCtrl.text);
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (err != null) {
        _error = err;
      } else {
        _sent = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Caregiver Access')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.paperWhite,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.mark_email_read_outlined,
                            color: AppColors.lightPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Calm, step-by-step recovery',
                          style: textTheme.titleLarge?.copyWith(
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Enter the email linked to your family account. We will send a secure one-time link to reset your caregiver password without affecting your child's profile.",
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  StitchCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Caregiver Email Address',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _sending ? null : _sendReset,
                          icon: const Icon(Icons.send_rounded),
                          label: Text(_sending ? 'Sending...' : 'Send Secure Reset Link'),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.errorContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _error!,
                              style: textTheme.bodyMedium?.copyWith(color: AppColors.errorSoft),
                            ),
                          ),
                        ],
                        if (_sent) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.calmGreenContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.onCalmGreenContainer,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Password reset email sent to ${_emailCtrl.text.trim()}.',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: AppColors.onCalmGreenContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Return to Login'),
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
