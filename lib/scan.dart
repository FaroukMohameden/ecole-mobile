import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'api.dart';
import 'push.dart';
import 'screens.dart';
import 'staff.dart';
import 'theme.dart';

const _tr = <String, Map<String, String>>{
  'title': {'ar': 'امسح رمز QR', 'fr': 'Scannez votre QR code'},
  'hint': {
    'ar': 'وجّه الكاميرا نحو رمز QR الذي سلّمته لك المدرسة',
    'fr': "Placez le QR code remis par l'école dans le cadre",
  },
  'manual': {'ar': 'الدخول بالبريد وكلمة المرور', 'fr': 'Me connecter avec e-mail et mot de passe'},
  'invalid': {'ar': 'رمز QR غير صالح', 'fr': 'QR code non reconnu'},
  'noCam': {
    'ar': 'لا يمكن استعمال الكاميرا. اسمح بالوصول إليها من إعدادات الهاتف.',
    'fr': "Caméra indisponible. Autorisez son accès dans les réglages du téléphone.",
  },
  'connecting': {'ar': 'جارٍ الاتصال…', 'fr': 'Connexion…'},
};

String _s(BuildContext c, String k) => _tr[k]![isAr(c) ? 'ar' : 'fr']!;

/// Premier écran tant que l'on n'est pas connecté : la caméra lit le QR code
/// d'accès remis à l'inscription (adresse du serveur + identifiants) et connecte
/// directement. La connexion manuelle reste accessible en secours.
class ScanLoginScreen extends StatefulWidget {
  const ScanLoginScreen({super.key});
  @override
  State<ScanLoginScreen> createState() => _ScanLoginScreenState();
}

class _ScanLoginScreenState extends State<ScanLoginScreen> {
  final _controller = MobileScannerController(
      formats: const [BarcodeFormat.qrCode], detectionSpeed: DetectionSpeed.noDuplicates);
  bool _busy = false;
  String? _error;

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_busy) return;
    final raw = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
    if (raw == null) return;
    final qr = QrAcces.parse(raw);
    if (qr == null) {
      setState(() => _error = _s(context, 'invalid'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Api.loginWithQr(qr);
      Push.register();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => homeForRole()), (_) => false);
    } on ApiException {
      if (mounted) setState(() => _error = t(context, 'badLogin'));
    } catch (_) {
      if (mounted) setState(() => _error = t(context, 'neterr'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final side = (MediaQuery.sizeOf(context).width * .68).clamp(200.0, 320.0);
    return Scaffold(
      backgroundColor: Em.dark,
      body: Stack(fit: StackFit.expand, children: [
        MobileScanner(
          controller: _controller,
          onDetect: _onDetect,
          errorBuilder: (context, error) => Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(_s(context, 'noCam'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5)),
            ),
          ),
        ),
        Center(
          child: Container(
            width: side,
            height: side,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
        ),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Align(alignment: AlignmentDirectional.centerEnd, child: langButton(context)),
            ),
            const SizedBox(height: 12),
            _banner(_s(context, 'title'), big: true),
            const SizedBox(height: 8),
            _banner(_s(context, 'hint')),
            const Spacer(),
            if (_error != null) _banner(_error!, color: Em.danger),
            if (_busy) _banner(_s(context, 'connecting')),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: FilledButton.tonal(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const LoginScreen())),
                child: Text(_s(context, 'manual')),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _banner(String text, {bool big = false, Color? color}) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color ?? Colors.black54,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(text,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.white,
                fontSize: big ? 20 : 14,
                fontWeight: big ? FontWeight.w800 : FontWeight.w500)),
      );
}
