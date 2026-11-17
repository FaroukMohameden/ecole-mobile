import 'package:flutter/material.dart';

import 'api.dart';
import 'main.dart';
import 'push.dart';
import 'scan.dart';
import 'screens_phase2.dart';
import 'staff.dart';
import 'theme.dart';
import 'widgets.dart';

const _tr = <String, Map<String, String>>{
  'title': {'ar': 'المدرسة - الأولياء', 'fr': 'Elmedrassa - Parents'},
  'app': {'ar': 'المدرسة', 'fr': 'Elmedrassa'},
  'appSub': {'ar': 'فضاء الأولياء', 'fr': 'Espace parents'},
  'portal': {'ar': 'الأولياء والإدارة', 'fr': 'Parents & administration'},
  'tagline': {'ar': 'تابع مسيرة أبنائك الدراسية بكل سهولة', 'fr': 'Suivez la scolarité de vos enfants, simplement'},
  'loginTitle': {'ar': 'مرحبًا بك', 'fr': 'Bienvenue'},
  'loginSub': {'ar': 'سجّل الدخول للمتابعة', 'fr': 'Connectez-vous pour continuer'},
  'email': {'ar': 'البريد الإلكتروني', 'fr': 'Adresse e-mail'},
  'password': {'ar': 'كلمة المرور', 'fr': 'Mot de passe'},
  'login': {'ar': 'دخول', 'fr': 'Se connecter'},
  'badLogin': {'ar': 'بيانات الدخول غير صحيحة', 'fr': 'Identifiants incorrects'},
  'forbidden': {'ar': 'هذا الحساب ليس حساب ولي أمر', 'fr': "Ce compte n'est pas un compte parent"},
  'neterr': {'ar': 'تعذر الاتصال بالخادم', 'fr': 'Serveur injoignable'},
  'notes': {'ar': 'النقاط', 'fr': 'Notes'},
  'absences': {'ar': 'الغياب', 'fr': 'Absences'},
  'edt': {'ar': 'الجدول', 'fr': 'Emploi du temps'},
  'pay': {'ar': 'الأداءات', 'fr': 'Paiements'},
  'avg': {'ar': 'المعدل العام', 'fr': 'Moyenne générale'},
  'none': {'ar': 'لا توجد بيانات', 'fr': 'Aucune donnée'},
  'logout': {'ar': 'تسجيل الخروج', 'fr': 'Se déconnecter'},
  'confirmLogout': {'ar': 'هل تريد تسجيل الخروج؟', 'fr': 'Voulez-vous vous déconnecter ?'},
  'cancel': {'ar': 'إلغاء', 'fr': 'Annuler'},
  'retry': {'ar': 'إعادة المحاولة', 'fr': 'Réessayer'},
  'unjust': {'ar': 'غير مبررة', 'fr': 'non justifiées'},
  'paid': {'ar': 'المدفوع', 'fr': 'Payé'},
  'left': {'ar': 'المتبقي', 'fr': 'Restant'},
  'news': {'ar': 'الأخبار', 'fr': 'Actualités'},
  'remarks': {'ar': 'الملاحظات', 'fr': 'Remarques'},
  'more': {'ar': 'المزيد', 'fr': 'Plus'},
  'notifs': {'ar': 'الإشعارات', 'fr': 'Notifications'},
  'markAll': {'ar': 'تعيين الكل كمقروء', 'fr': 'Tout marquer comme lu'},
  'FELICITATION': {'ar': 'تهنئة', 'fr': 'Félicitation'},
  'OBSERVATION': {'ar': 'ملاحظة', 'fr': 'Observation'},
  'AVERTISSEMENT': {'ar': 'تنبيه', 'fr': 'Avertissement'},
  'nokids': {'ar': 'لا يوجد أبناء مسجلون', 'fr': 'Aucun enfant rattaché'},
  'evals': {'ar': 'التقييمات', 'fr': 'Évaluations'},
  'nEvals': {'ar': 'تقييم', 'fr': 'évaluations'},
  'best': {'ar': 'أفضل نقطة', 'fr': 'Meilleure note'},
  'absTotal': {'ar': 'المجموع', 'fr': 'Total'},
  'unjustCap': {'ar': 'غير مبررة', 'fr': 'Non justifiées'},
  'justified': {'ar': 'مبررة', 'fr': 'Justifiées'},
  'absent': {'ar': 'غائب', 'fr': 'Absent'},
  'RETARD': {'ar': 'تأخر', 'fr': 'Retard'},
  'ABSENCE': {'ar': 'غياب', 'fr': 'Absence'},
  'JOURNEE': {'ar': 'يوم كامل', 'fr': 'Journée'},
  'MATIN': {'ar': 'صباحًا', 'fr': 'Matin'},
  'APRES_MIDI': {'ar': 'مساءً', 'fr': 'Après-midi'},
  'DEVOIR': {'ar': 'فرض', 'fr': 'Devoir'},
  'COMPOSITION': {'ar': 'اختبار', 'fr': 'Composition'},
  'INTERROGATION': {'ar': 'استجواب', 'fr': 'Interrogation'},
  'LUN': {'ar': 'الاثنين', 'fr': 'Lundi'},
  'MAR': {'ar': 'الثلاثاء', 'fr': 'Mardi'},
  'MER': {'ar': 'الأربعاء', 'fr': 'Mercredi'},
  'JEU': {'ar': 'الخميس', 'fr': 'Jeudi'},
  'VEN': {'ar': 'الجمعة', 'fr': 'Vendredi'},
  'SAM': {'ar': 'السبت', 'fr': 'Samedi'},
  'DIM': {'ar': 'الأحد', 'fr': 'Dimanche'},
  'payRate': {'ar': 'نسبة السداد', 'fr': 'Taux de règlement'},
  'receipts': {'ar': 'الوصولات', 'fr': 'Reçus'},
  'language': {'ar': 'اللغة', 'fr': 'Langue'},
  'account': {'ar': 'الحساب', 'fr': 'Compte'},
  'services': {'ar': 'الخدمات', 'fr': 'Services'},
  'edtHint': {'ar': 'حصص الأسبوع', 'fr': 'Séances de la semaine'},
  'payHint': {'ar': 'الرسوم والوصولات', 'fr': 'Frais et reçus'},
  'hello': {'ar': 'مرحبًا', 'fr': 'Bonjour'},
  'noNews': {'ar': 'لا توجد أخبار حاليًا', 'fr': 'Aucune actualité pour le moment'},
  'noNotes': {'ar': 'لا توجد نقاط بعد', 'fr': 'Aucune note pour le moment'},
  'noRemarks': {'ar': 'لا توجد ملاحظات', 'fr': 'Aucune remarque'},
  'noAbs': {'ar': 'لا غياب مسجل، أحسنتم!', 'fr': 'Aucune absence, bravo !'},
  'noNotifs': {'ar': 'لا توجد إشعارات', 'fr': 'Aucune notification'},
};

String t(BuildContext c, String k) => _tr[k]![Localizations.localeOf(c).languageCode] ?? k;
bool isAr(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

void toggleLang(BuildContext c) =>
    localeNotifier.value = isAr(c) ? const Locale('fr') : const Locale('ar');

Widget langButton(BuildContext c) => GlassButton(text: isAr(c) ? 'FR' : 'عربي', onTap: () => toggleLang(c));

Future<void> confirmLogout(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      icon: const Center(child: IconBadge(Icons.logout_rounded, color: Em.danger, size: 56)),
      content: Text(t(c, 'confirmLogout'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(t(c, 'cancel'))),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Em.danger, minimumSize: const Size(130, 44)),
          onPressed: () => Navigator.pop(c, true),
          child: Text(t(c, 'logout')),
        ),
      ],
    ),
  );
  if (ok != true) return;
  await Api.logout();
  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ScanLoginScreen()), (_) => false);
}

// ───────────────────────── Connexion ─────────────────────────

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  bool _hide = true;
  String? _error;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Api.login(_email.text.trim(), _pass.text);
      Push.register();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => homeForRole()), (_) => false);
    } on ApiException {
      setState(() => _error = t(context, 'badLogin'));
    } catch (_) {
      setState(() => _error = t(context, 'neterr'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Em.dark,
      body: Container(
        decoration: const BoxDecoration(gradient: Em.heroGradient),
        child: CustomPaint(
          painter: StarPatternPainter(alpha: .08, anchor: const Offset(.5, .2)),
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, cons) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: cons.maxHeight),
                  child: IntrinsicHeight(
                  child: Column(children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Align(alignment: AlignmentDirectional.centerEnd, child: langButton(context)),
                    ),
                    const SizedBox(height: 18),
                    Reveal(
                      child: Column(children: [
                        Container(
                          width: 132,
                          height: 132,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: [
                              Colors.white.withValues(alpha: .22),
                              Colors.white.withValues(alpha: .0),
                            ]),
                          ),
                          child: Container(
                            width: 104,
                            height: 104,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(32),
                              gradient: const LinearGradient(
                                  begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Em.light, Em.dark]),
                              border: Border.all(color: Colors.white.withValues(alpha: .35), width: 1.5),
                              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 26, offset: Offset(0, 12))],
                            ),
                            child: const BrandMark(size: 66),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(t(context, 'app'),
                            style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: Colors.white, height: 1.1)),
                        const SizedBox(height: 8),
                        Pill(t(context, 'portal'), onDark: true, icon: Icons.family_restroom_rounded),
                        const SizedBox(height: 14),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(t(context, 'tagline'),
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: .85), height: 1.5)),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 28),
                    Expanded(
                      child: Reveal(
                      index: 3,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                        decoration: const BoxDecoration(
                          color: Em.bg,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(t(context, 'loginTitle'),
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Em.ink)),
                          const SizedBox(height: 4),
                          Text(t(context, 'loginSub'), style: const TextStyle(color: Em.ink3, fontSize: 14)),
                          const SizedBox(height: 22),
                          TextField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textDirection: TextDirection.ltr,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                                labelText: t(context, 'email'), prefixIcon: const Icon(Icons.mail_outline_rounded)),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _pass,
                            obscureText: _hide,
                            textDirection: TextDirection.ltr,
                            decoration: InputDecoration(
                              labelText: t(context, 'password'),
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                icon: Icon(_hide ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                                onPressed: () => setState(() => _hide = !_hide),
                              ),
                            ),
                            onSubmitted: (_) => _submit(),
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 200),
                            child: _error == null
                                ? const SizedBox(width: double.infinity)
                                : Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(top: 14),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(color: Em.danger50, borderRadius: BorderRadius.circular(12)),
                                    child: Row(children: [
                                      const Icon(Icons.error_outline_rounded, color: Em.danger, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(_error!, style: const TextStyle(color: Em.danger, fontWeight: FontWeight.w600))),
                                    ]),
                                  ),
                          ),
                          const SizedBox(height: 22),
                          FilledButton(
                            onPressed: _busy ? null : _submit,
                            child: _busy
                                ? const SizedBox(
                                    height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                                : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                    Text(t(context, 'login')),
                                    const SizedBox(width: 8),
                                    Icon(isAr(context) ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded, size: 20),
                                  ]),
                          ),
                          const SizedBox(height: 22),
                          Center(
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const BrandMark(size: 18, color: Em.primary),
                              const SizedBox(width: 8),
                              Text('Elmedrassa', style: TextStyle(color: Em.ink3.withValues(alpha: .9), fontWeight: FontWeight.w700)),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                    ),
                  ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Accueil parent ─────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic>? _kids;
  String? _error;
  int _kid = 0;
  int _tab = 0;
  int _unread = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _loadBadge();
  }

  Future<void> _loadBadge() async {
    try {
      final d = await Api.get('/api/parent/notifications/');
      if (mounted) setState(() => _unread = d['nonLues'] as int);
    } catch (_) {}
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      _kids = null;
    });
    try {
      final d = await Api.get('/api/parent/enfants/');
      setState(() => _kids = d as List);
    } on ApiException catch (e) {
      if (e.status == 401) return _toLogin();
      setState(() => _error = e.status == 403 ? 'forbidden' : 'neterr');
    } catch (_) {
      setState(() => _error = 'neterr');
    }
  }

  void _toLogin() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ScanLoginScreen()));
  }

  String _name(Map k, bool ar) => (ar ? k['nomCompletAr'] : k['nomCompletFr']) ?? '';

  Widget _header(BuildContext context, bool ar) {
    final kids = _kids;
    final k = (kids != null && kids.isNotEmpty) ? kids[_kid] as Map<String, dynamic> : null;
    return HeroHeader(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const BrandMark(size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t(context, 'app'),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white, height: 1.1)),
                Text(t(context, 'appSub'),
                    style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: .75), height: 1.2)),
              ]),
            ),
            langButton(context),
            const SizedBox(width: 8),
            GlassButton(
              icon: Icons.notifications_none_rounded,
              badge: _unread,
              onTap: () async {
                await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen()));
                _loadBadge();
              },
            ),
          ]),
          if (kids != null && kids.length > 1) ...[
            const SizedBox(height: 16),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (var i = 0; i < kids.length; i++)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _kid = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 14, 6),
                          decoration: BoxDecoration(
                            color: i == _kid ? Colors.white : Colors.white.withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: Colors.white.withValues(alpha: i == _kid ? 1 : .22)),
                          ),
                          child: Row(children: [
                            Avatar(_name(kids[i], ar), size: 30),
                            const SizedBox(width: 8),
                            Text(_name(kids[i], ar).split(' ').first,
                                style: TextStyle(
                                    fontWeight: FontWeight.w700, color: i == _kid ? Em.deep : Colors.white)),
                          ]),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (k != null) ...[
            const SizedBox(height: 18),
            Row(children: [
              Avatar(_name(k, ar), size: 60, ring: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_name(k, ar),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white, height: 1.2)),
                  const SizedBox(height: 6),
                  if ((ar ? k['classeAr'] : k['classeFr']) != null)
                    Pill((ar ? k['classeAr'] : k['classeFr']) as String, onDark: true, icon: Icons.school_rounded),
                ]),
              ),
            ]),
          ],
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ar = isAr(context);
    final kids = _kids;
    Widget body;
    if (_error != null) {
      body = ErrorView(text: t(context, _error!), retry: t(context, 'retry'), onRetry: _load);
    } else if (kids == null) {
      body = const SkeletonList();
    } else if (kids.isEmpty) {
      body = EmptyView(icon: Icons.child_care_rounded, text: t(context, 'nokids'));
    } else {
      final id = (kids[_kid] as Map)['id'];
      body = AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: KeyedSubtree(
          key: ValueKey('$id-$_tab'),
          child: switch (_tab) {
            0 => const NewsTab(),
            1 => NotesTab(id: id),
            2 => RemarquesTab(id: id),
            3 => AbsencesTab(id: id),
            _ => MoreTab(id: id),
          },
        ),
      );
    }

    return Scaffold(
      body: Column(children: [
        _header(context, ar),
        Expanded(child: body),
      ]),
      bottomNavigationBar: FloatNav(
        index: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: [
          NavItem(Icons.campaign_outlined, Icons.campaign_rounded, t(context, 'news')),
          NavItem(Icons.grade_outlined, Icons.grade_rounded, t(context, 'notes')),
          NavItem(Icons.rate_review_outlined, Icons.rate_review_rounded, t(context, 'remarks')),
          NavItem(Icons.event_busy_outlined, Icons.event_busy_rounded, t(context, 'absences')),
          NavItem(Icons.grid_view_outlined, Icons.grid_view_rounded, t(context, 'more')),
        ],
      ),
    );
  }
}

// ───────────────────────── Briques communes ─────────────────────────

/// Charge une ressource puis construit le contenu.
class Loader extends StatefulWidget {
  final String path;
  final Widget Function(BuildContext, dynamic) builder;
  const Loader(this.path, this.builder, {super.key});
  @override
  State<Loader> createState() => _LoaderState();
}

class _LoaderState extends State<Loader> {
  late Future<dynamic> _f = Api.get(widget.path);
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _f,
      builder: (c, s) {
        if (s.connectionState != ConnectionState.done) return const SkeletonList();
        if (s.hasError) {
          return ErrorView(
              text: t(c, 'neterr'), retry: t(c, 'retry'), onRetry: () => setState(() => _f = Api.get(widget.path)));
        }
        return RefreshIndicator(
          color: Em.primary,
          onRefresh: () async {
            setState(() => _f = Api.get(widget.path));
            await _f;
          },
          child: widget.builder(c, s.data),
        );
      },
    );
  }
}

Widget emptyState(BuildContext c, [IconData icon = Icons.inbox_rounded, String? key]) =>
    EmptyView(icon: icon, text: t(c, key ?? 'none'));

const listPadding = EdgeInsets.fromLTRB(16, 14, 16, 24);

double? numOf(dynamic v) => v == null ? null : double.tryParse('$v');

String fmt(double v) {
  final s = v.toStringAsFixed(2);
  return s.replaceFirst(RegExp(r'\.?0+$'), '');
}

// ───────────────────────── Notes ─────────────────────────

class NotesTab extends StatelessWidget {
  final int id;
  const NotesTab({super.key, required this.id});
  @override
  Widget build(BuildContext context) => Loader('/api/parent/enfants/$id/notes/', (c, d) {
        final ar = isAr(c);
        final notes = d['notes'] as List;
        if (notes.isEmpty) return ListView(children: [SizedBox(height: 380, child: emptyState(c, Icons.grade_outlined, 'noNotes'))]);
        final avg = numOf(d['moyenneGenerale']);
        double? best;
        for (final n in notes) {
          final v = numOf(n['valeur']), b = numOf(n['bareme']);
          if (n['absent'] != true && v != null && b != null && b > 0) {
            final r = v / b * 20;
            if (best == null || r > best) best = r;
          }
        }
        final col = avg == null ? Em.ink3 : scoreColor(avg / 20);
        return ListView(padding: listPadding, children: [
          Reveal(
            child: SoftCard(
              padding: const EdgeInsets.all(18),
              child: Row(children: [
                RingGauge(
                  value: (avg ?? 0) / 20,
                  color: col,
                  size: 112,
                  center: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(avg == null ? '-' : fmt(avg),
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: col, height: 1)),
                    const Text('/ 20', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12, color: Em.ink3)),
                  ]),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t(c, 'avg'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Em.ink)),
                    const SizedBox(height: 10),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      Pill('${notes.length} ${t(c, 'nEvals')}', color: Em.info, icon: Icons.assignment_outlined),
                      if (best != null)
                        Pill('${t(c, 'best')} ${fmt(best)}', color: Em.success, icon: Icons.emoji_events_outlined),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
          SectionTitle(t(c, 'evals')),
          for (var i = 0; i < notes.length; i++)
            Reveal(index: i + 1, child: _noteCard(c, notes[i], ar)),
        ]);
      });

  Widget _noteCard(BuildContext c, Map n, bool ar) {
    final absent = n['absent'] == true;
    final v = numOf(n['valeur']), b = numOf(n['bareme']) ?? 20;
    final ratio = (v != null && b > 0) ? v / b : 0.0;
    final col = absent || v == null ? Em.ink3 : scoreColor(ratio);
    final label = (n['titre'] ?? '') != '' ? n['titre'] : (_tr[n['type']]?[ar ? 'ar' : 'fr'] ?? n['type']);
    return SoftCard(
      accent: col,
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(ar ? n['matiereAr'] : n['matiereFr'],
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Em.ink)),
            const SizedBox(height: 3),
            Text('$label  •  ${n['date']}', style: const TextStyle(fontSize: 12.5, color: Em.ink3)),
            if ((n['observation'] ?? '') != '') ...[
              const SizedBox(height: 6),
              BidiText('“${n['observation']}”', style: const TextStyle(fontSize: 13, color: Em.ink2, fontStyle: FontStyle.italic)),
            ],
            if (!absent && v != null) ...[const SizedBox(height: 10), Bar(ratio, color: col, h: 6)],
          ]),
        ),
        const SizedBox(width: 14),
        if (absent)
          Pill(t(c, 'absent'), color: Em.ink3)
        else
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text(v == null ? '-' : fmt(v),
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: col, height: 1)),
            Text('/${fmt(b)}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 12, color: Em.ink3)),
          ]),
      ]),
    );
  }
}

// ───────────────────────── Absences ─────────────────────────

class AbsencesTab extends StatelessWidget {
  final int id;
  const AbsencesTab({super.key, required this.id});
  @override
  Widget build(BuildContext context) => Loader('/api/parent/enfants/$id/absences/', (c, d) {
        final list = d['absences'] as List;
        if (list.isEmpty) return ListView(children: [SizedBox(height: 380, child: emptyState(c, Icons.verified_rounded, 'noAbs'))]);
        final total = d['total'] as int, unj = d['nonJustifiees'] as int;
        return ListView(padding: listPadding, children: [
          Reveal(
            child: Row(children: [
              Expanded(child: StatTile(icon: Icons.event_busy_rounded, label: t(c, 'absTotal'), value: total, color: Em.primary)),
              const SizedBox(width: 10),
              Expanded(child: StatTile(icon: Icons.report_gmailerrorred_rounded, label: t(c, 'unjustCap'), value: unj, color: Em.danger)),
              const SizedBox(width: 10),
              Expanded(child: StatTile(icon: Icons.task_alt_rounded, label: t(c, 'justified'), value: total - unj, color: Em.info)),
            ]),
          ),
          SectionTitle(t(c, 'absences')),
          for (var i = 0; i < list.length; i++)
            Reveal(index: i + 1, child: _absCard(c, list[i])),
        ]);
      });

  Widget _absCard(BuildContext c, Map a) {
    final late = a['type'] == 'RETARD';
    final just = a['justifiee'] == true;
    final col = just ? Em.info : (late ? Em.warning : Em.danger);
    final ar = isAr(c);
    return SoftCard(
      accent: col,
      child: Row(children: [
        IconBadge(late ? Icons.schedule_rounded : Icons.event_busy_rounded, color: col),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${a['date']}', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: Em.ink)),
            const SizedBox(height: 3),
            Text(
              [
                _tr[a['type']]?[ar ? 'ar' : 'fr'] ?? a['type'],
                _tr[a['moment']]?[ar ? 'ar' : 'fr'] ?? a['moment'],
                if ((a['motif'] ?? '') != '') a['motif'],
              ].join('  •  '),
              style: const TextStyle(fontSize: 12.5, color: Em.ink3),
            ),
          ]),
        ),
        Pill(just ? t(c, 'justified') : t(c, 'unjustCap'), color: just ? Em.info : Em.danger),
      ]),
    );
  }
}

// ───────────────────────── Emploi du temps ─────────────────────────

class EdtTab extends StatelessWidget {
  final int id;
  const EdtTab({super.key, required this.id});
  static const _order = ['LUN', 'MAR', 'MER', 'JEU', 'VEN', 'SAM', 'DIM'];
  @override
  Widget build(BuildContext context) => Loader('/api/parent/enfants/$id/emploi-du-temps/', (c, d) {
        final list = d as List;
        if (list.isEmpty) return ListView(children: [SizedBox(height: 380, child: emptyState(c, Icons.calendar_month_outlined))]);
        final ar = isAr(c);
        final byDay = <String, List>{};
        for (final s in list) {
          byDay.putIfAbsent(s['jour'], () => []).add(s);
        }
        final days = byDay.keys.toList()..sort((a, b) => _order.indexOf(a).compareTo(_order.indexOf(b)));
        var n = 0;
        return ListView(padding: listPadding, children: [
          for (final day in days) ...[
            SectionTitle(_tr[day]?[ar ? 'ar' : 'fr'] ?? day),
            for (final s in byDay[day]!)
              Reveal(
                index: n++,
                child: SoftCard(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  child: Row(children: [
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      Text((s['heureDebut'] as String).substring(0, 5),
                          style: const TextStyle(fontWeight: FontWeight.w800, color: Em.primary, fontSize: 15)),
                      Container(width: 2, height: 10, margin: const EdgeInsets.symmetric(vertical: 2), color: Em.primary100),
                      Text((s['heureFin'] as String).substring(0, 5), style: const TextStyle(color: Em.ink3, fontSize: 12.5)),
                    ]),
                    const SizedBox(width: 14),
                    Container(width: 1, height: 44, color: Em.line),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(ar ? s['matiereAr'] : s['matiereFr'],
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Em.ink)),
                        if (s['enseignantNom'] != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Row(children: [
                              const Icon(Icons.person_outline_rounded, size: 15, color: Em.ink3),
                              const SizedBox(width: 4),
                              Expanded(child: Text('${s['enseignantNom']}', style: const TextStyle(fontSize: 12.5, color: Em.ink3))),
                            ]),
                          ),
                      ]),
                    ),
                  ]),
                ),
              ),
          ],
        ]);
      });
}

// ───────────────────────── Paiements ─────────────────────────

class PaiementsTab extends StatelessWidget {
  final int id;
  const PaiementsTab({super.key, required this.id});
  @override
  Widget build(BuildContext context) => Loader('/api/parent/enfants/$id/paiements/', (c, d) {
        final s = d['solde'];
        final list = d['paiements'] as List;
        if (s == null) return ListView(children: [SizedBox(height: 380, child: emptyState(c, Icons.payments_outlined))]);
        final paid = numOf(s['totalPaye']) ?? 0, left = numOf(s['totalRestant']) ?? 0;
        final total = paid + left;
        final rate = total > 0 ? paid / total : 1.0;
        return ListView(padding: listPadding, children: [
          Reveal(
            child: SoftCard(
              gradient: Em.heroGradient,
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: _amount(t(c, 'paid'), paid, Em.goldLight)),
                  Container(width: 1, height: 44, color: Colors.white24),
                  const SizedBox(width: 18),
                  Expanded(child: _amount(t(c, 'left'), left, Colors.white)),
                ]),
                const SizedBox(height: 18),
                Row(children: [
                  Text(t(c, 'payRate'), style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 13)),
                  const Spacer(),
                  Text('${(rate * 100).round()}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 8),
                Bar(rate, color: Em.goldLight, h: 8),
              ]),
            ),
          ),
          if (list.isNotEmpty) SectionTitle(t(c, 'receipts')),
          for (var i = 0; i < list.length; i++)
            Reveal(
              index: i + 1,
              child: SoftCard(
                child: Row(children: [
                  const IconBadge(Icons.receipt_long_rounded, color: Em.success),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${list[i]['mois']}', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: Em.ink)),
                      const SizedBox(height: 2),
                      Text('${list[i]['date']}  •  ${list[i]['recuNumero']}',
                          style: const TextStyle(fontSize: 12.5, color: Em.ink3)),
                    ]),
                  ),
                  Text(fmt(numOf(list[i]['montant']) ?? 0),
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Em.success)),
                ]),
              ),
            ),
        ]);
      });

  Widget _amount(String label, double v, Color c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 13)),
        const SizedBox(height: 4),
        Text(fmt(v), style: TextStyle(color: c, fontSize: 26, fontWeight: FontWeight.w800, height: 1.1)),
      ]);
}
