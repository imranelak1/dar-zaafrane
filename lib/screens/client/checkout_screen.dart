import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/cart.dart';
import '../../theme/brand.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import 'tracking_screen.dart';
import '../../widgets/zellige.dart';

/// Adresse, mode de paiement (carte en mode test ou espèces) et validation.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  late final _address = TextEditingController(
    text: context.read<AppState>().currentUser?.address ?? '',
  );
  final _note = TextEditingController();
  final _card = TextEditingController();
  final _expiry = TextEditingController();
  final _cvc = TextEditingController();
  PaymentMethod _payment = PaymentMethod.carteTest;
  bool _paying = false;
  String? _cardError;

  @override
  void dispose() {
    for (final c in [_address, _note, _card, _expiry, _cvc]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _digits => _card.text.replaceAll(RegExp(r'\D'), '');

  static bool _luhn(String digits) {
    var sum = 0;
    for (var i = 0; i < digits.length; i++) {
      var d = int.parse(digits[digits.length - 1 - i]);
      if (i.isOdd) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
    }
    return sum % 10 == 0;
  }

  void _fillTestCard() {
    final next = DateTime.now().add(const Duration(days: 400));
    setState(() {
      _card.text = '4242 4242 4242 4242';
      _expiry.text =
          '${next.month.toString().padLeft(2, '0')}/${(next.year % 100).toString().padLeft(2, '0')}';
      _cvc.text = '123';
      _cardError = null;
    });
  }

  Future<void> _pay() async {
    if (_paying) return;
    setState(() => _cardError = null);
    if (!_form.currentState!.validate()) return;
    final cart = context.read<Cart>();
    final state = context.read<AppState>();

    final payment = _payment;
    final digits = _digits;
    final address = _address.text.trim();
    final note = _note.text.trim();
    setState(() => _paying = true);
    // Simule l'aller-retour vers un prestataire de paiement (mode test).
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    if (payment == PaymentMethod.carteTest && digits == '4000000000000002') {
      setState(() {
        _paying = false;
        _cardError = 'Carte refusée par la banque (carte de test « refus »). Essayez 4242 4242 4242 4242.';
      });
      return;
    }

    late final Order order;
    try {
      order = await state.placeOrderAsync(
        lines: cart.lines,
        address: address,
        payment: payment,
        cardLast4: payment == PaymentMethod.carteTest
            ? digits.substring(digits.length - 4)
            : null,
        promo: cart.promo,
        note: note,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _paying = false);
      showSnack(context, e.message);
      return;
    }
    if (!mounted) return;
    cart.clear();
    final nav = Navigator.of(context);
    nav.popUntil((r) => r.isFirst);
    nav.push(
      MaterialPageRoute(
        builder: (_) => TrackingScreen(orderId: order.id, justPlaced: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final brand = context.brand;

    return Scaffold(
      appBar: DzAppBar(title: const Text('Paiement')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Text('Livraison', style: context.text.titleLarge),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              autofillHints: const [AutofillHints.fullStreetAddress],
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Adresse de livraison',
                hintText: 'N°, rue, code postal, ville',
              ),
              validator: (v) => (v == null || v.trim().length < 8)
                  ? 'Indiquez une adresse complète.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: 'Instructions au livreur',
                hintText: 'Code porte, étage…',
                helperText: 'Facultatif',
              ),
            ),
            const SizedBox(height: 28),
            Text('Paiement', style: context.text.titleLarge),
            const SizedBox(height: 12),
            RadioGroup<PaymentMethod>(
              groupValue: _payment,
              onChanged: (v) => setState(() => _payment = v!),
              child: Column(
                children: [
                  for (final p in PaymentMethod.values)
                    RadioListTile<PaymentMethod>(
                      value: p,
                      contentPadding: EdgeInsets.zero,
                      title: Text(p.label),
                      secondary: Icon(
                        p == PaymentMethod.carteTest
                            ? Icons.credit_card_outlined
                            : Icons.payments_outlined,
                      ),
                    ),
                ],
              ),
            ),
            if (_payment == PaymentMethod.carteTest) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.science_outlined,
                      color: context.colors.onSecondaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Mode test : aucun débit réel. Carte 4242 4242 4242 4242 acceptée, 4000 0000 0000 0002 refusée.',
                        style: context.text.bodySmall!.copyWith(
                          color: context.colors.onSecondaryContainer,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _fillTestCard,
                      child: const Text('Remplir'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _card,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.creditCardNumber],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  _CardNumberFormatter(),
                ],
                decoration: InputDecoration(
                  labelText: 'Numéro de carte',
                  prefixIcon: const Icon(Icons.credit_card_outlined),
                  errorText: _cardError,
                  errorMaxLines: 3,
                ),
                validator: (_) {
                  if (_digits.length != 16) {
                    return 'Le numéro doit contenir 16 chiffres.';
                  }
                  if (!_luhn(_digits)) return 'Numéro de carte invalide.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expiry,
                      keyboardType: TextInputType.number,
                      autofillHints: const [
                        AutofillHints.creditCardExpirationDate,
                      ],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        _ExpiryFormatter(),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Expiration',
                        hintText: 'MM/AA',
                      ),
                      validator: (v) {
                        final m = RegExp(r'^(\d{2})/(\d{2})$')
                            .firstMatch(v ?? '');
                        if (m == null) return 'Format MM/AA.';
                        final month = int.parse(m[1]!),
                            year = 2000 + int.parse(m[2]!);
                        if (month < 1 || month > 12) return 'Mois invalide.';
                        final now = DateTime.now();
                        if (DateTime(
                          year,
                          month + 1,
                        ).isBefore(DateTime(now.year, now.month + 1))) {
                          return 'Carte expirée.';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _cvc,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      autofillHints: const [
                        AutofillHints.creditCardSecurityCode,
                      ],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'CVC',
                        hintText: '3 chiffres',
                      ),
                      validator: (v) =>
                          (v ?? '').length != 3 ? '3 chiffres.' : null,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 28),
            Text('Récapitulatif', style: context.text.titleLarge),
            if (cart.restaurant case final r?)
              Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 4),
                child: Text(
                  'Chez ${r.name} · ${r.address}',
                  style: context.text.bodySmall!.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            for (final l in cart.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 32,
                      child: Text(
                        '${l.quantity}×',
                        style: context.text.bodyMedium!.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(l.dish.name, style: context.text.bodyMedium),
                    ),
                    Text(
                      dirhams(l.totalCents),
                      style: context.text.bodyMedium!.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(),
            ),
            AmountRow(label: 'Sous-total', cents: cart.subtotalCents),
            AmountRow(
              label: cart.deliveryFeeCents == 0
                  ? 'Livraison offerte'
                  : 'Livraison',
              cents: cart.deliveryFeeCents,
            ),
            if (cart.discountCents > 0)
              AmountRow(
                label: 'Remise ${cart.promo!.code}',
                cents: cart.discountCents,
                negative: true,
              ),
            AmountRow(label: 'Total', cents: cart.totalCents, strong: true),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: brand.card,
          border: Border(top: BorderSide(color: brand.hairline)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: FilledButton(
              onPressed: _paying || cart.isEmpty ? null : _pay,
              child: _paying
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: context.colors.onPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text('Paiement en cours…'),
                      ],
                    )
                  : Text(
                      _payment == PaymentMethod.carteTest
                          ? 'Payer ${dirhams(cart.totalCents)}'
                          : 'Commander · ${dirhams(cart.totalCents)}',
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(' ', '');
    final capped = digits.length > 16 ? digits.substring(0, 16) : digits;
    final b = StringBuffer();
    for (var i = 0; i < capped.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(capped[i]);
    }
    final s = b.toString();
    return TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var d = newValue.text.replaceAll('/', '');
    if (d.length > 4) d = d.substring(0, 4);
    final s = d.length > 2 ? '${d.substring(0, 2)}/${d.substring(2)}' : d;
    return TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}
