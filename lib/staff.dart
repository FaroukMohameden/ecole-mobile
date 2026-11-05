import 'package:flutter/material.dart';

import 'api.dart';
import 'main.dart';
import 'screens.dart';
import 'theme.dart';

const _s = <String, Map<String, String>>{
  'dash': {'ar': 'لوحة القيادة', 'fr': 'Tableau de bord'},
  'classes': {'ar': 'الأقسام', 'fr': 'Classes'},
  'publish': {'ar': 'نشر خبر', 'fr': 'Publier'},
  'pupils': {'ar': 'التلاميذ', 'fr': 'Élèves'},
  'active': {'ar': 'التلاميذ المسجلون', 'fr': 'Élèves inscrits'},
  'groups': {'ar': 'الأقسام', 'fr': 'Classes'},
  'newReg': {'ar': 'تسجيلات جديدة هذا الشهر', 'fr': 'Inscriptions ce mois'},
  'absToday': {'ar': 'غياب اليوم', 'fr': 'Absents aujourd\'hui'},
  'unpaid': {'ar': 'متأخرات الأداء', 'fr': 'Impayés'},
  'unpaidPupils': {'ar': 'تلميذ متأخر', 'fr': 'élèves en retard'},
  'roll': {'ar': 'تسجيل الغياب', 'fr': 'Appel du jour'},
  'remark': {'ar': 'ملاحظة لتلميذ', 'fr': 'Remarque sur un élève'},
  'save': {'ar': 'حفظ', 'fr': 'Enregistrer'},
  'saved': {'ar': 'تم الحفظ', 'fr': 'Enregistré'},
  'failed': {'ar': 'تعذر الحفظ', 'fr': 'Échec de l\'enregistrement'},
  'noaccess': {'ar': 'ليست لديك صلاحية', 'fr': 'Accès non autorisé'},
  'pTitle': {'ar': 'العنوان', 'fr': 'Titre'},
  'pBody': {'ar': 'المحتوى', 'fr': 'Contenu'},
  'target': {'ar': 'الفئة المستهدفة', 'fr': 'Destinataires'},
  'allSchool': {'ar': 'كل المدرسة', 'fr': 'Toute l\'école'},
  'sent': {'ar': 'تم النشر وإشعار الأولياء', 'fr': 'Publié, parents notifiés'},
  'type': {'ar': 'النوع', 'fr': 'Type'},
  'pupil': {'ar': 'التلميذ', 'fr': 'Élève'},
  'content': {'ar': 'الملاحظة', 'fr': 'Remarque'},
  'present': {'ar': 'حاضر', 'fr': 'Présent'},
};

String ts(BuildContext c, String k) => _s[k]![Localizations.localeOf(c).languageCode] ?? k;

const staffRoles = {'SUPERADMIN', 'DIRECTEUR', 'SECRETARIAT', 'ENSEIGNANT'};

/// Écran d'accueil selon le rôle du compte connecté.
Widget homeForRole() =>
    (Api.role == null || Api.role == 'PARENT') ? const HomeScreen() : const StaffHome();

void _toast(BuildContext c, String msg) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(msg)));

class StaffHome extends StatefulWidget {
  const StaffHome({super.key});
  @override
  State<StaffHome> createState() => _StaffHomeState();
}

class _StaffHomeState extends State<StaffHome> {
  int _tab = 0;
  bool get _isTeacher => Api.role == 'ENSEIGNANT';

  @override
  Widget build(BuildContext context) {
    final pages = <(String, IconData, Widget)>[
      if (!_isTeacher) ('dash', Icons.dashboard_outlined, const DashboardTab()),
      ('classes', Icons.groups_outlined, const ClassesTab()),
      if (!_isTeacher) ('publish', Icons.campaign_outlined, const PublishTab()),
    ];
    final i = _tab.clamp(0, pages.length - 1);
    return Scaffold(
      appBar: AppBar(title: Text(t(context, 'title')), actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => localeNotifier.value = isAr(context) ? const Locale('fr') : const Locale('ar'),
          child: Text(isAr(context) ? 'FR' : 'عربي'),
        ),
        IconButton(
          tooltip: t(context, 'logout'),
          icon: const Icon(Icons.logout),
          onPressed: () async {
            await Api.logout();
            if (!context.mounted) return;
            Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()));
          },
        ),
      ]),
      body: pages[i].$3,
      bottomNavigationBar: pages.length < 2
          ? null
          : NavigationBar(
              selectedIndex: i,
              onDestinationSelected: (v) => setState(() => _tab = v),
              destinations: [
                for (final p in pages)
                  NavigationDestination(icon: Icon(p.$2), label: ts(context, p.$1)),
              ],
            ),
    );
  }
}

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});
  @override
  Widget build(BuildContext context) => Loader('/api/dashboard/summary/', (c, d) {
        Widget stat(String label, Object? value, {Color color = Em.primary}) => Card(
              child: ListTile(
                title: Text(label),
                trailing: Text('${value ?? '-'}',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
              ),
            );
        final eff = d['effectif'];
        final abs = d['absences'];
        final imp = d['impayes'];
        if (eff == null) return emptyState(c);
        return ListView(padding: const EdgeInsets.all(12), children: [
          if (d['annee'] != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(d['annee']['nomFr'], style: const TextStyle(color: Em.ink2)),
            ),
          stat(ts(c, 'active'), eff['actifs']),
          stat(ts(c, 'groups'), eff['sousClasses']),
          stat(ts(c, 'newReg'), eff['nouvellesInscriptions'], color: Em.info),
          if (abs != null) stat(ts(c, 'absToday'), abs['total'], color: Em.danger),
          if (imp != null)
            Card(
              child: ListTile(
                title: Text(ts(c, 'unpaid')),
                subtitle: Text('${imp['eleves']} ${ts(c, 'unpaidPupils')}'),
                trailing: Text('${(imp['total'] as num).round()}',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold, color: Em.warning)),
              ),
            ),
        ]);
      });
}

class ClassesTab extends StatelessWidget {
  const ClassesTab({super.key});
  @override
  Widget build(BuildContext context) => Loader('/api/communication/classes/', (c, d) {
        final list = d as List;
        if (list.isEmpty) return emptyState(c);
        return ListView(padding: const EdgeInsets.all(12), children: [
          for (final k in list)
            Card(
              child: ListTile(
                leading: const Icon(Icons.groups, color: Em.primary),
                title: Text(isAr(c) ? k['classeAr'] : k['classeFr']),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(c).push(MaterialPageRoute(
                    builder: (_) => ClassScreen(
                        id: k['id'] as int,
                        name: isAr(c) ? k['classeAr'] : k['classeFr']))),
              ),
            ),
        ]);
      });
}

String _today() => DateTime.now().toIso8601String().substring(0, 10);

class ClassScreen extends StatelessWidget {
  final int id;
  final String name;
  const ClassScreen({super.key, required this.id, required this.name});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(name)),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.fact_check_outlined, color: Em.primary),
              title: Text(ts(context, 'roll')),
              subtitle: Text(_today()),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => RollScreen(classId: id))),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.rate_review_outlined, color: Em.primary),
              title: Text(ts(context, 'remark')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => RemarkFormScreen(classId: id))),
            ),
          ),
        ]),
      );
}

/// Appel du jour : bascule présent/absent puis enregistre en une fois.
class RollScreen extends StatefulWidget {
  final int classId;
  const RollScreen({super.key, required this.classId});
  @override
  State<RollScreen> createState() => _RollScreenState();
}

class _RollScreenState extends State<RollScreen> {
  List<dynamic>? _rows;
  String? _error;
  bool _saving = false;

  String get _path => '/api/absences/absences/appel/?sousClasse=${widget.classId}&date=${_today()}';

  @override
  void initState() {
    super.initState();
    Api.get(_path).then((d) {
      if (mounted) setState(() => _rows = d['lignes'] as List);
    }).catchError((e) {
      if (mounted) setState(() => _error = (e is ApiException && e.status == 403) ? 'noaccess' : 'retry');
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await Api.post('/api/absences/absences/appel/', body: {
        'sousClasse': widget.classId,
        'date': _today(),
        'lignes': [
          for (final r in _rows!)
            {
              'eleve': r['eleve']['id'],
              'present': r['present'],
              'type': r['type'],
              'justifiee': r['justifiee'],
              'motif': r['motif'],
            }
        ],
      });
      if (!mounted) return;
      _toast(context, ts(context, 'saved'));
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted) _toast(context, ts(context, 'failed'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    return Scaffold(
      appBar: AppBar(title: Text(ts(context, 'roll'))),
      body: _error != null
          ? Center(child: Text(_error == 'noaccess' ? ts(context, 'noaccess') : t(context, 'neterr')))
          : rows == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(padding: const EdgeInsets.all(12), children: [
                  for (final r in rows)
                    Card(
                      child: SwitchListTile(
                        activeColor: Em.success,
                        title: Text(isAr(context) ? r['eleve']['nomCompletAr'] : r['eleve']['nomCompletFr']),
                        subtitle: Text(r['present'] == true ? ts(context, 'present') : t(context, 'absences'),
                            style: TextStyle(color: r['present'] == true ? Em.success : Em.danger)),
                        value: r['present'] == true,
                        onChanged: (v) => setState(() => r['present'] = v),
                      ),
                    ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(ts(context, 'save')),
                  ),
                ]),
    );
  }
}

class RemarkFormScreen extends StatefulWidget {
  final int classId;
  const RemarkFormScreen({super.key, required this.classId});
  @override
  State<RemarkFormScreen> createState() => _RemarkFormScreenState();
}

class _RemarkFormScreenState extends State<RemarkFormScreen> {
  List<dynamic>? _pupils;
  int? _pupil;
  String _type = 'OBSERVATION';
  final _text = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    Api.get('/api/absences/absences/appel/?sousClasse=${widget.classId}&date=${_today()}')
        .then((d) {
      if (mounted) setState(() => _pupils = [for (final r in d['lignes']) r['eleve']]);
    }).catchError((_) {
      if (mounted) setState(() => _pupils = []);
    });
  }

  Future<void> _save() async {
    if (_pupil == null || _text.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      await Api.post('/api/communication/remarques/', body: {
        'eleve': _pupil,
        'type': _type,
        'contenu': _text.text.trim(),
      });
      if (!mounted) return;
      _toast(context, ts(context, 'sent'));
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted) _toast(context, ts(context, 'failed'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = isAr(context);
    return Scaffold(
      appBar: AppBar(title: Text(ts(context, 'remark'))),
      body: _pupils == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: [
              DropdownButtonFormField<int>(
                decoration: InputDecoration(labelText: ts(context, 'pupil')),
                items: [
                  for (final p in _pupils!)
                    DropdownMenuItem(
                        value: p['id'] as int,
                        child: Text(ar ? p['nomCompletAr'] : p['nomCompletFr'],
                            overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() => _pupil = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(labelText: ts(context, 'type')),
                value: _type,
                items: [
                  for (final k in ['FELICITATION', 'OBSERVATION', 'AVERTISSEMENT'])
                    DropdownMenuItem(value: k, child: Text(t(context, k))),
                ],
                onChanged: (v) => setState(() => _type = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _text,
                maxLines: 5,
                decoration: InputDecoration(labelText: ts(context, 'content')),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(ts(context, 'save')),
              ),
            ]),
    );
  }
}

class PublishTab extends StatefulWidget {
  const PublishTab({super.key});
  @override
  State<PublishTab> createState() => _PublishTabState();
}

class _PublishTabState extends State<PublishTab> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  List<dynamic> _classes = [];
  int? _target; // null = toute l'école
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    Api.get('/api/communication/classes/').then((d) {
      if (mounted) setState(() => _classes = d as List);
    }).catchError((_) {});
  }

  Future<void> _send() async {
    if (_title.text.trim().isEmpty || _body.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      await Api.post('/api/communication/actualites/', body: {
        'titre': _title.text.trim(),
        'contenu': _body.text.trim(),
        if (_target != null) 'sousClasse': _target,
      });
      _title.clear();
      _body.clear();
      if (mounted) _toast(context, ts(context, 'sent'));
    } catch (_) {
      if (mounted) _toast(context, ts(context, 'failed'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = isAr(context);
    return ListView(padding: const EdgeInsets.all(16), children: [
      TextField(controller: _title, decoration: InputDecoration(labelText: ts(context, 'pTitle'))),
      const SizedBox(height: 12),
      TextField(
          controller: _body,
          maxLines: 6,
          decoration: InputDecoration(labelText: ts(context, 'pBody'))),
      const SizedBox(height: 12),
      DropdownButtonFormField<int?>(
        decoration: InputDecoration(labelText: ts(context, 'target')),
        value: _target,
        items: [
          DropdownMenuItem<int?>(value: null, child: Text(ts(context, 'allSchool'))),
          for (final k in _classes)
            DropdownMenuItem<int?>(
                value: k['id'] as int, child: Text(ar ? k['classeAr'] : k['classeFr'])),
        ],
        onChanged: (v) => setState(() => _target = v),
      ),
      const SizedBox(height: 16),
      FilledButton(onPressed: _saving ? null : _send, child: Text(ts(context, 'publish'))),
    ]);
  }
}
