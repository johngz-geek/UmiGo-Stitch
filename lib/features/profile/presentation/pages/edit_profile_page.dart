import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _nicknameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  String? _selectedGender;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final profile = context.read<ProfileBloc>().state.profile;
    if (profile != null) {
      _nicknameCtrl.text = profile.displayName ?? profile.username ?? '';
      _bioCtrl.text = profile.bio ?? '';
      _selectedGender = profile.gender;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nicknameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final state = context.read<ProfileBloc>().state;
    final profile = state.profile;
    if (profile == null) return;
    final updated = profile.copyWith(
      displayName: _nicknameCtrl.text.trim(),
      bio: _bioCtrl.text.trim(),
      gender: _selectedGender,
    );
    context.read<ProfileBloc>().add(ProfileEvent.updateProfile(updated));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profile = context.watch<ProfileBloc>().state.profile;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: TextButton(
          onPressed: () => context.pop(),
          child: Text(l10n.cancel, style: const TextStyle(color: Colors.white70, fontSize: 16)),
        ),
        title: Text(l10n.editProfile, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        actions: [
          TextButton(
            onPressed: _save,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(l10n.save, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]),
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 52,
                    backgroundImage: profile?.avatarUrl != null ? NetworkImage(profile!.avatarUrl!) : null,
                    backgroundColor: const Color(0xFF1A1A24),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.filter_frames, color: Colors.white70, size: 18),
                  label: Text(l10n.changeFrame, style: const TextStyle(color: Colors.white70)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _FieldLabel(l10n.nickname),
          _TextField(controller: _nicknameCtrl, hint: ''),
          const SizedBox(height: 16),
          _FieldLabel(l10n.bio),
          _TextField(controller: _bioCtrl, hint: '', maxLines: 3),
          const SizedBox(height: 16),
          _FieldLabel(l10n.gender),
          Row(
            children: [
              _GenderChip(label: l10n.male, selected: _selectedGender == 'male', onTap: () => setState(() => _selectedGender = 'male')),
              const SizedBox(width: 12),
              _GenderChip(label: l10n.female, selected: _selectedGender == 'female', onTap: () => setState(() => _selectedGender = 'female')),
            ],
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(text, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  const _TextField({required this.controller, required this.hint, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

class _GenderChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _GenderChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFF8B5CF6),
      backgroundColor: Colors.white.withValues(alpha: 0.05),
      labelStyle: TextStyle(color: selected ? Colors.white : Colors.white.withValues(alpha: 0.7)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
