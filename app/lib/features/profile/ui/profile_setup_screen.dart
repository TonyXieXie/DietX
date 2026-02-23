import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_providers.dart';
import '../../../core/profile/profile_providers.dart';
import '../../../core/profile/user_profile.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key, this.initial});

  final UserProfile? initial;

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  late String _gender;
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _gender = (initial?.gender.isNotEmpty ?? false) ? initial!.gender : 'unknown';
    if (initial != null && initial.heightCm > 0) {
      _heightController.text = initial.heightCm.toString();
    }
    if (initial != null && initial.weightKg > 0) {
      _weightController.text = initial.weightKg.toString();
    }
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);

    final height = int.tryParse(_heightController.text.trim());
    final weight = double.tryParse(_weightController.text.trim());

    if (height == null || height < 80 || height > 260) {
      setState(() => _error = '请输入正确的身高（80-260 cm）');
      return;
    }
    if (weight == null || weight < 20 || weight > 500) {
      setState(() => _error = '请输入正确的体重（20-500 kg）');
      return;
    }

    try {
      await ref.read(profileProvider.notifier).saveBaseInfo(
            gender: _gender,
            heightCm: height,
            weightKg: weight,
          );
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileState = ref.watch(profileProvider);
    final saving = profileState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('基础信息'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: saving
                ? null
                : () {
                    ref.read(authProvider.notifier).logout();
                  },
            child: const Text('退出'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text(
            '先补全基础信息',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '用于计算目标热量与生成更贴合的饮食计划。',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '性别',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          _GenderSelector(
            value: _gender,
            onChanged: saving ? null : (v) => setState(() => _gender = v),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _heightController,
            enabled: !saving,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: '身高（cm）',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _weightController,
            enabled: !saving,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => saving ? null : _submit(),
            decoration: const InputDecoration(
              labelText: '体重（kg）',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: saving ? null : _submit,
            child: Text(saving ? '保存中…' : '完成'),
          ),
        ],
      ),
    );
  }
}

class _GenderSelector extends StatelessWidget {
  const _GenderSelector({
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: 'male', label: Text('男')),
        ButtonSegment(value: 'female', label: Text('女')),
        ButtonSegment(value: 'unknown', label: Text('不填')),
      ],
      selected: {value},
      onSelectionChanged: onChanged == null
          ? null
          : (selection) {
              final v = selection.isEmpty ? 'unknown' : selection.first;
              onChanged?.call(v);
            },
    );
  }
}

