import 'package:flutter/material.dart';

import 'api.dart';
import 'main.dart';
import 'screens_phase2.dart';
import 'staff.dart';
import 'theme.dart';

const _tr = <String, Map<String, String>>{
  'title': {'ar': 'المدرسة - الأولياء', 'fr': 'Elmedrassa - Parents'},
  'email': {'ar': 'البريد الإلكتروني', 'fr': 'E-mail'},
  'password': {'ar': 'كلمة المرور', 'fr': 'Mot de passe'},
  'login': {'ar': 'دخول', 'fr': 'Connexion'},
  'badLogin': {'ar': 'بيانات الدخول غير صحيحة', 'fr': 'Identifiants incorrects'},
  'forbidden': {'ar': 'هذا الحساب ليس حساب ولي أمر', 'fr': "Ce compte n'est pas un compte parent"},
  'neterr': {'ar': 'تعذر الاتصال بالخادم', 'fr': 'Serveur injoignable'},
  'notes': {'ar': 'النقاط', 'fr': 'Notes'},
  'absences': {'ar': 'الغياب', 'fr': 'Absences'},
  'edt': {'ar': 'الجدول', 'fr': 'Emploi du temps'},
  'pay': {'ar': 'الأداءات', 'fr': 'Paiements'},
  'avg': {'ar': 'المعدل العام', 'fr': 'Moyenne générale'},
  'none': {'ar': 'لا توجد بيانات', 'fr': 'Aucune donnée'},
  'logout': {'ar': 'خروج', 'fr': 'Déconnexion'},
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
};

String t(BuildContext c, String k) =>
    _tr[k]![Localizations.localeOf(c).languageCode] ?? k;
bool isAr(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

Widget _langButton() => ValueListenableBuilder<Locale>(
      valueListenable: localeNotifier,
      builder: (_, l, __) => TextButton(
        style: TextButton.styleFrom(foregroundColor: Colors.white),
        onPressed: () => localeNotifier.value =
            l.languageCode == 'ar' ? const Locale('fr') : const Locale('ar'),
        child: Text(l.languageCode == 'ar' ? 'FR' : 'عربي'),
      ),
    );

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Api.login(_email.text.trim(), _pass.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => homeForRole()));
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
      appBar: AppBar(title: Text(t(context, 'title')), actions: [_langButton()]),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.school, size: 64, color: Em.primary),
              const SizedBox(height: 24),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: t(context, 'email')),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pass,
                obscureText: true,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: t(context, 'password')),
                onSubmitted: (_) => _submit(),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(_error!, style: const TextStyle(color: Em.danger)),
                ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(t(context, 'login')),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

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
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final ar = isAr(context);
    final kids = _kids;
    Widget body;
    if (_error != null) {
      body = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(t(context, _error!)),
          TextButton(onPressed: _load, child: Text(t(context, 'retry'))),
        ]),
      );
    } else if (kids == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (kids.isEmpty) {
      body = Center(child: Text(t(context, 'nokids')));
    } else {
      final k = kids[_kid] as Map<String, dynamic>;
      final id = k['id'];
      body = Column(children: [
        if (kids.length > 1)
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                for (var i = 0; i < kids.length; i++)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(ar ? kids[i]['nomCompletAr'] : kids[i]['nomCompletFr']),
                      selected: i == _kid,
                      onSelected: (_) => setState(() => _kid = i),
                    ),
                  ),
              ],
            ),
          ),
        ListTile(
          title: Text(ar ? k['nomCompletAr'] : k['nomCompletFr'],
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18)),
          subtitle: Text((ar ? k['classeAr'] : k['classeFr']) ?? ''),
        ),
        Expanded(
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
        ),
      ]);
    }

    return Scaffold(
      appBar: AppBar(title: Text(t(context, 'title')), actions: [
        _langButton(),
        IconButton(
          tooltip: t(context, 'notifs'),
          icon: Badge(
            isLabelVisible: _unread > 0,
            label: Text('$_unread'),
            child: const Icon(Icons.notifications_outlined),
          ),
          onPressed: () async {
            await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()));
            _loadBadge();
          },
        ),
        IconButton(
          tooltip: t(context, 'logout'),
          icon: const Icon(Icons.logout),
          onPressed: () async {
            await Api.logout();
            _toLogin();
          },
        ),
      ]),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.campaign_outlined), label: t(context, 'news')),
          NavigationDestination(icon: const Icon(Icons.grade_outlined), label: t(context, 'notes')),
          NavigationDestination(icon: const Icon(Icons.rate_review_outlined), label: t(context, 'remarks')),
          NavigationDestination(icon: const Icon(Icons.event_busy_outlined), label: t(context, 'absences')),
          NavigationDestination(icon: const Icon(Icons.more_horiz), label: t(context, 'more')),
        ],
      ),
    );
  }
}

/// Charge une ressource puis construit le contenu.
class Loader extends StatefulWidget {
  final String path;
  final Widget Function(BuildContext, dynamic) builder;
  const Loader(this.path, this.builder);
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
        if (s.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (s.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(() => _f = Api.get(widget.path)),
              child: Text(t(c, 'retry')),
            ),
          );
        }
        return widget.builder(c, s.data);
      },
    );
  }
}

Widget emptyState(BuildContext c) => Center(child: Text(t(c, 'none')));

class NotesTab extends StatelessWidget {
  final int id;
  const NotesTab({super.key, required this.id});
  @override
  Widget build(BuildContext context) => Loader('/api/parent/enfants/$id/notes/', (c, d) {
        final ar = isAr(c);
        final notes = d['notes'] as List;
        if (notes.isEmpty) return emptyState(c);
        return ListView(padding: const EdgeInsets.all(12), children: [
          Card(
            color: Em.primary50,
            child: ListTile(
              title: Text(t(c, 'avg')),
              trailing: Text('${d['moyenneGenerale'] ?? '-'} / 20',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold, color: Em.primary)),
            ),
          ),
          for (final n in notes)
            Card(
              child: ListTile(
                title: Text(ar ? n['matiereAr'] : n['matiereFr']),
                subtitle: Text('${n['date']}  •  ${n['titre'] != '' ? n['titre'] : n['type']}'
                    '${(n['observation'] ?? '') != '' ? '\n${n['observation']}' : ''}'),
                trailing: Text(
                  n['absent'] == true ? '—' : '${n['valeur'] ?? '-'}/${double.parse(n['bareme']).toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ]);
      });
}

class AbsencesTab extends StatelessWidget {
  final int id;
  const AbsencesTab({super.key, required this.id});
  @override
  Widget build(BuildContext context) => Loader('/api/parent/enfants/$id/absences/', (c, d) {
        final list = d['absences'] as List;
        if (list.isEmpty) return emptyState(c);
        return ListView(padding: const EdgeInsets.all(12), children: [
          Card(
            child: ListTile(
              title: Text('${d['total']}  ${t(c, 'absences')}'),
              subtitle: Text('${d['nonJustifiees']} ${t(c, 'unjust')}'),
            ),
          ),
          for (final a in list)
            Card(
              child: ListTile(
                leading: Icon(a['type'] == 'RETARD' ? Icons.schedule : Icons.event_busy,
                    color: a['justifiee'] == true ? Em.info : Em.danger),
                title: Text('${a['date']}'),
                subtitle: Text('${a['moment']}${(a['motif'] ?? '') != '' ? ' • ${a['motif']}' : ''}'),
              ),
            ),
        ]);
      });
}

class EdtTab extends StatelessWidget {
  final int id;
  const EdtTab({super.key, required this.id});
  @override
  Widget build(BuildContext context) =>
      Loader('/api/parent/enfants/$id/emploi-du-temps/', (c, d) {
        final list = d as List;
        if (list.isEmpty) return emptyState(c);
        return ListView(padding: const EdgeInsets.all(12), children: [
          for (final s in list)
            Card(
              child: ListTile(
                leading: Text(s['jour'], style: const TextStyle(fontWeight: FontWeight.bold)),
                title: Text(isAr(c) ? s['matiereAr'] : s['matiereFr']),
                subtitle: Text('${(s['heureDebut'] as String).substring(0, 5)} - '
                    '${(s['heureFin'] as String).substring(0, 5)}'
                    '${s['enseignantNom'] != null ? ' • ${s['enseignantNom']}' : ''}'),
              ),
            ),
        ]);
      });
}

class PaiementsTab extends StatelessWidget {
  final int id;
  const PaiementsTab({super.key, required this.id});
  @override
  Widget build(BuildContext context) => Loader('/api/parent/enfants/$id/paiements/', (c, d) {
        final s = d['solde'];
        final list = d['paiements'] as List;
        if (s == null) return emptyState(c);
        return ListView(padding: const EdgeInsets.all(12), children: [
          Card(
            color: Em.primary50,
            child: ListTile(
              title: Text('${t(c, 'paid')}: ${s['totalPaye']}'),
              subtitle: Text('${t(c, 'left')}: ${s['totalRestant']}'),
            ),
          ),
          for (final p in list)
            Card(
              child: ListTile(
                leading: const Icon(Icons.receipt_long, color: Em.success),
                title: Text('${p['mois']} • ${p['montant']}'),
                subtitle: Text('${p['date']}  ${p['recuNumero']}'),
              ),
            ),
        ]);
      });
}
