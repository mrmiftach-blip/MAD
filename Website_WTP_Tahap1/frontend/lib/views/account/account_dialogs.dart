import 'package:flutter/material.dart';

import '../../core/utils/validators.dart';
import '../../data/models/account_model.dart';
import '../../data/models/user_model.dart';
import '../../viewmodels/account_viewmodel.dart';

/// Form tambah akun ([account] null) atau ubah akun.
class AccountFormDialog extends StatefulWidget {
  const AccountFormDialog({super.key, required this.vm, this.account, this.isSelf = false});

  final AccountViewModel vm;
  final AccountModel? account;

  /// Akun milik Super User yang sedang login: role & status tidak bisa diubah
  final bool isSelf;

  @override
  State<AccountFormDialog> createState() => _AccountFormDialogState();
}

class _AccountFormDialogState extends State<AccountFormDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.account?.name);
  late final _email = TextEditingController(text: widget.account?.email);
  final _password = TextEditingController();
  late UserRole _role = widget.account?.role ?? UserRole.user;
  late bool _isActive = widget.account?.isActive ?? true;
  bool _saving = false;
  String? _error;

  bool get _isNew => widget.account == null;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final name = _name.text.trim();
    final error = _isNew
        ? await widget.vm.create(
            name: name, email: _email.text.trim(), password: _password.text, role: _role)
        : await widget.vm
            .update(widget.account!.id, name: name, role: _role, isActive: _isActive);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(_isNew ? 'Tambah akun' : 'Ubah akun'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              TextFormField(
                controller: _name,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Nama', counterText: ''),
                validator: (v) => (v ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              TextFormField(
                controller: _email,
                enabled: _isNew,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: Validators.email,
              ),
              if (_isNew) _PasswordField(controller: _password, label: 'Password'),
              InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Role',
                  helperText: widget.isSelf ? 'Role akun Anda sendiri tidak bisa diubah' : null,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<UserRole>(
                    value: _role,
                    isDense: true,
                    isExpanded: true,
                    items: [
                      for (final r in UserRole.values)
                        DropdownMenuItem(value: r, child: Text(r.label)),
                    ],
                    onChanged: widget.isSelf ? null : (r) => setState(() => _role = r!),
                  ),
                ),
              ),
              if (!_isNew && !widget.isSelf)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Akun aktif'),
                  subtitle: const Text('Akun nonaktif tidak bisa login'),
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
              if (_error != null) _ErrorText(_error!),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(onPressed: _saving ? null : _save, child: const Text('Simpan')),
      ],
    );
  }
}

/// Ganti password akun sendiri atau akun lain.
class PasswordDialog extends StatefulWidget {
  const PasswordDialog(
      {super.key, required this.vm, required this.account, required this.isSelf});

  final AccountViewModel vm;
  final AccountModel account;
  final bool isSelf;

  @override
  State<PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<PasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.vm.changePassword(widget.account.id, _password.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Ganti password'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Text('${widget.account.name}\n${widget.account.email}'),
              _PasswordField(controller: _password, label: 'Password baru'),
              _PasswordField(
                controller: _repeat,
                label: 'Ulangi password baru',
                validator: (v) => v == _password.text ? null : 'Password tidak sama',
              ),
              Text(widget.isSelf
                  ? 'Setelah diganti, Anda perlu login ulang.'
                  : 'Setelah diganti, akun ini perlu login ulang.'),
              if (_error != null) _ErrorText(_error!),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(onPressed: _saving ? null : _save, child: const Text('Simpan')),
      ],
    );
  }
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({required this.controller, required this.label, this.validator});

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String>? validator;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      decoration: InputDecoration(
        labelText: widget.label,
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Tampilkan' : 'Sembunyikan',
          icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
      validator: widget.validator ?? Validators.newPassword,
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);
  final String message;

  @override
  Widget build(BuildContext context) =>
      Text(message, style: TextStyle(color: Theme.of(context).colorScheme.error));
}
