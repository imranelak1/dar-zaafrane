import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/seed.dart';
import '../../state/app_state.dart';
import '../../theme/brand.dart';
import '../../widgets/zellige.dart';
import 'signup_screen.dart';
import 'validators.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _emailError = _passwordError = null);
    if (!_form.currentState!.validate()) return;
    try {
      context.read<AppState>().signIn(_email.text, _password.text);
      TextInput.finishAutofillContext();
    } on AuthException catch (e) {
      setState(() {
        if (e.field == 'email') {
          _emailError = e.message;
        } else {
          _passwordError = e.message;
        }
      });
    }
  }

  void _demo(String email) {
    _email.text = email;
    _password.text = kDemoPassword;
    _submit();
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final wide = MediaQuery.sizeOf(context).width > 720;

    final header = Container(
      color: brand.shell,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            const Positioned.fill(child: ZelligeWall()),
            // La photo se fond dans le mur carrelé : le titre repose sur le zellige.
            Positioned.fill(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                  stops: [0.0, 0.55],
                ).createShader(rect),
                child: Opacity(
                  opacity: .78,
                  child: Image.asset(
                    'assets/dishes/hero_restaurant.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(),
                    semanticLabel: 'Table dressée de plats marocains',
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 72, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dar Zaafrane',
                    style: context.text.displaySmall!.copyWith(
                      color: brand.onShell,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Cuisine marocaine, du tajine au thé à la menthe, livrée chez vous.',
                    style: context.text.bodyLarge!.copyWith(
                      color: brand.onShellMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final form = Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Connexion', style: context.text.headlineSmall),
              const SizedBox(height: 20),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [
                  AutofillHints.email,
                  AutofillHints.username,
                ],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Adresse e-mail',
                  errorText: _emailError,
                ),
                validator: validateEmail,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: _obscure,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Mot de passe',
                  errorText: _passwordError,
                  suffixIcon: IconButton(
                    tooltip: _obscure
                        ? 'Afficher le mot de passe'
                        : 'Masquer le mot de passe',
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Saisissez votre mot de passe.'
                    : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                child: const Text('Se connecter'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const SignupScreen())),
                child: const Text('Pas encore de compte ? Créer un compte'),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(child: Divider(color: brand.hairline)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'Comptes de démonstration',
                      style: context.text.labelLarge!.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: brand.hairline)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Mot de passe : $kDemoPassword. Un appui suffit pour entrer.',
                textAlign: TextAlign.center,
                style: context.text.bodySmall!.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _DemoButton(
                    icon: Icons.person_outline,
                    label: 'Client',
                    onTap: () => _demo('client@demo.fr'),
                  ),
                  _DemoButton(
                    icon: Icons.storefront_outlined,
                    label: 'Restaurateur',
                    onTap: () => _demo('resto@demo.fr'),
                  ),
                  _DemoButton(
                    icon: Icons.delivery_dining_outlined,
                    label: 'Livreur',
                    onTap: () => _demo('livreur@demo.fr'),
                  ),
                  _DemoButton(
                    icon: Icons.map_outlined,
                    label: 'Opérations',
                    onTap: () => _demo('ops@demo.fr'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      body: wide
          ? Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Expanded(child: header),
                      const ZelligeFrieze(height: 18),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: form,
                      ),
                    ),
                  ),
                ),
              ],
            )
          : SingleChildScrollView(
              child: Column(
                children: [header, const ZelligeFrieze(height: 18), form],
              ),
            ),
    );
  }
}

class _DemoButton extends StatelessWidget {
  const _DemoButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}
