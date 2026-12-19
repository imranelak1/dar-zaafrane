import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/cart.dart';
import '../../theme/brand.dart';
import '../../widgets/common.dart';
import '../auth/validators.dart';
import '../../widgets/zellige.dart';

/// Profil : informations personnelles, mot de passe, déconnexion.
/// Partagé par les trois rôles ; l'historique client est dans « Commandes ».
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.onShowOrders});
  final VoidCallback? onShowOrders;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final AppUser _user = context.read<AppState>().currentUser!;
  late final _name = TextEditingController(text: _user.name);
  late final _email = TextEditingController(text: _user.email);
  late final _phone = TextEditingController(text: _user.phone);
  late final _address = TextEditingController(text: _user.address);
  String? _emailError;
  bool _dirty = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _emailError = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<AppState>().updateProfileAsync(
        name: _name.text,
        email: _email.text,
        phone: _phone.text,
        address: _address.text,
      );
      if (!mounted) return;
      setState(() => _dirty = false);
      FocusScope.of(context).unfocus();
      showSnack(context, 'Profil enregistré');
    } on AuthException catch (e) {
      if (mounted) setState(() => _emailError = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _signOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text('Votre panier sera vidé.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    context.read<Cart>().clear();
    context.read<AppState>().signOut();
  }

  Future<void> _resetDemo() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Réinitialiser la démo ?'),
        content: const Text(
          'Plats, commandes, avis et codes promo reviennent à leur état d’origine. '
          'Les comptes créés pendant la démo sont supprimés.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    context.read<Cart>().clear();
    await context.read<AppState>().resetDemo();
    if (mounted) showSnack(context, 'Démo réinitialisée');
  }

  Future<void> _changePassword() async {
    final current = TextEditingController();
    final next = TextEditingController();
    final key = GlobalKey<FormState>();
    String? currentError;
    var saving = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            MediaQuery.viewInsetsOf(ctx).bottom + 24,
          ),
          child: Form(
            key: key,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Changer de mot de passe', style: ctx.text.titleLarge),
                const SizedBox(height: 16),
                TextFormField(
                  controller: current,
                  obscureText: true,
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    labelText: 'Mot de passe actuel',
                    errorText: currentError,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: next,
                  obscureText: true,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: const InputDecoration(
                    labelText: 'Nouveau mot de passe',
                    helperText: '8 caractères minimum',
                  ),
                  validator: validateNewPassword,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (saving || !key.currentState!.validate()) return;
                          setSheet(() => saving = true);
                          try {
                            await ctx.read<AppState>().changePasswordAsync(
                              current.text,
                              next.text,
                            );
                            if (!mounted || !ctx.mounted) return;
                            Navigator.pop(ctx);
                            showSnack(context, 'Mot de passe modifié');
                          } on AuthException catch (e) {
                            if (!ctx.mounted) return;
                            setSheet(() {
                              currentError = e.message;
                              saving = false;
                            });
                          }
                        },
                  child: const Text('Enregistrer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    current.dispose();
    next.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final state = context.watch<AppState>();
    final user = state.currentUser ?? _user;
    final isClient = user.role == UserRole.client;

    return Scaffold(
      appBar: DzAppBar(title: const Text('Profil')),
      body: Form(
        key: _form,
        onChanged: () => setState(() => _dirty = true),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: brand.accent,
                  foregroundColor: brand.onAccent,
                  child: Text(
                    user.name.isEmpty ? '?' : user.name.trim()[0].toUpperCase(),
                    style: context.text.headlineSmall!.copyWith(
                      color: brand.onAccent,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: context.text.titleLarge),
                      Text(
                        user.role.label,
                        style: context.text.bodyMedium!.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isClient && widget.onShowOrders != null) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: widget.onShowOrders,
                icon: const Icon(Icons.receipt_long_outlined),
                label: Text(
                  'Historique des commandes (${state.myOrders.length})',
                ),
              ),
            ],
            const SizedBox(height: 28),
            Text('Informations personnelles', style: context.text.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              decoration: const InputDecoration(labelText: 'Nom complet'),
              validator: validateName,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(
                labelText: 'Adresse e-mail',
                errorText: _emailError,
              ),
              validator: validateEmail,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: const InputDecoration(labelText: 'Téléphone'),
            ),
            if (isClient) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _address,
                autofillHints: const [AutofillHints.fullStreetAddress],
                decoration: const InputDecoration(
                  labelText: 'Adresse de livraison par défaut',
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _dirty && !_saving ? _save : null,
              child: const Text('Enregistrer les modifications'),
            ),
            const SizedBox(height: 32),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.lock_outline),
              title: const Text('Changer de mot de passe'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _changePassword,
            ),
            if (!state.connectedMode)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.restart_alt),
                title: const Text('Réinitialiser la démo'),
                subtitle: const Text('Avant une soutenance'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _resetDemo,
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.logout, color: context.colors.error),
              title: Text(
                'Se déconnecter',
                style: TextStyle(color: context.colors.error),
              ),
              onTap: _signOut,
            ),
          ],
        ),
      ),
    );
  }
}
