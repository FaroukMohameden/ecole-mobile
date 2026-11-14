import 'package:flutter/material.dart';

import 'api.dart';
import 'screens.dart';
import 'theme.dart';
import 'widgets.dart';

const _s = <String, Map<String, String>>{
  'dash': {'ar': 'لوحة القيادة', 'fr': 'Tableau de bord'},
  'classes': {'ar': 'الأقسام', 'fr': 'Classes'},
  'publish': {'ar': 'نشر خبر', 'fr': 'Publier'},
  'pupils': {'ar': 'التلاميذ', 'fr': 'Élèves'},
  'active': {'ar': 'التلاميذ المسجلون', 'fr': 'Élèves inscrits'},
  'groups': {'ar': 'الأقسام', 'fr': 'Classes'},
  'newReg': {'ar': 'تسجيلات جديدة', 'fr': 'Nouvelles inscriptions'},
  'newRegHint': {'ar': 'هذا الشهر', 'fr': 'ce mois'},
  'absToday': {'ar': 'غياب اليوم', 'fr': "Absents aujourd'hui"},
  'unpaid': {'ar': 'متأخرات الأداء', 'fr': 'Impayés'},
  'unpaidPupils': {'ar': 'تلميذ متأخر', 'fr': 'élèves en retard'},
  'roll': {'ar': 'تسجيل الغياب', 'fr': 'Appel du jour'},
  'rollHint': {'ar': 'سجّل حضور وغياب التلاميذ', 'fr': 'Notez présents et absents'},
  'remark': {'ar': 'ملاحظة لتلميذ', 'fr': 'Remarque sur un élève'},
  'remarkHint': {'ar': 'تهنئة أو ملاحظة أو تنبيه للولي', 'fr': 'Félicitation, observation ou avertissement'},
  'save': {'ar': 'حفظ', 'fr': 'Enregistrer'},
  'saved': {'ar': 'تم الحفظ', 'fr': 'Enregistré'},
  'failed': {'ar': 'تعذر الحفظ', 'fr': "Échec de l'enregistrement"},
  'noaccess': {'ar': 'ليست لديك صلاحية', 'fr': 'Accès non autorisé'},
  'pTitle': {'ar': 'العنوان', 'fr': 'Titre'},
  'pBody': {'ar': 'المحتوى', 'fr': 'Contenu'},
  'target': {'ar': 'الفئة المستهدفة', 'fr': 'Destinataires'},
  'allSchool': {'ar': 'كل المدرسة', 'fr': "Toute l'école"},
  'fillAll': {'ar': 'اكتب العنوان والمحتوى أولاً', 'fr': 'Renseignez le titre et le contenu'},
  'sent': {'ar': 'تم النشر وإشعار الأولياء', 'fr': 'Publié, parents notifiés'},
  'publishSub': {'ar': 'سيتلقى الأولياء إشعارًا فوريًا', 'fr': 'Les parents seront notifiés'},
  'type': {'ar': 'النوع', 'fr': 'Type'},
  'pupil': {'ar': 'التلميذ', 'fr': 'Élève'},
  'content': {'ar': 'الملاحظة', 'fr': 'Remarque'},
  'present': {'ar': 'حاضر', 'fr': 'Présent'},
  'presentCap': {'ar': 'الحاضرون', 'fr': 'Présents'},
  'staffSub': {'ar': 'فضاء الإدارة', 'fr': 'Espace administration'},
  'DIRECTEUR': {'ar': 'المدير', 'fr': 'Directeur'},
  'ENSEIGNANT': {'ar': 'أستاذ', 'fr': 'Enseignant'},
  'SECRETARIAT': {'ar': 'السكرتارية', 'fr': 'Secrétariat'},
  'SUPERADMIN': {'ar': 'مدير النظام', 'fr': 'Super admin'},
  'year': {'ar': 'السنة الدراسية', 'fr': 'Année scolaire'},
};

String ts(BuildContext c, String k) => _s[k]![Localizations.localeOf(c).languageCode] ?? k;

const staffRoles = {'SUPERADMIN', 'DIRECTEUR', 'SECRETARIAT', 'ENSEIGNANT'};

/// Écran d'accueil selon le rôle du compte connecté.
Widget homeForRole() =>
    (Api.role == null || Api.role == 'PARENT') ? const HomeScreen() : const StaffHome();

void _toast(BuildContext c, String msg) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(msg)));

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
    final pages = <(String, IconData, IconData, Widget)>[
      if (!_isTeacher) ('dash', Icons.dashboard_outlined, Icons.dashboard_rounded, const DashboardTab()),
      ('classes', Icons.groups_outlined, Icons.groups_rounded, const ClassesTab()),
      if (!_isTeacher) ('publish', Icons.campaign_outlined, Icons.campaign_rounded, const PublishTab()),
    ];
    final i = _tab.clamp(0, pages.length - 1);
    final role = _s.containsKey(Api.role) ? ts(context, Api.role!) : '';
    return Scaffold(
      body: Column(children: [
        HeroHeader(
          radius: 26,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
            child: Row(children: [
              const BrandMark(size: 34),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t(context, 'app'),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white, height: 1.1)),
                  Text(ts(context, 'staffSub'),
                      style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: .75), height: 1.2)),
                ]),
              ),
              if (role.isNotEmpty) ...[Pill(role, onDark: true, icon: Icons.verified_user_rounded), const SizedBox(width: 8)],
              langButton(context),
              const SizedBox(width: 8),
              GlassButton(icon: Icons.logout_rounded, onTap: () => confirmLogout(context)),
            ]),
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: KeyedSubtree(key: ValueKey(i), child: pages[i].$4),
          ),
        ),
      ]),
      bottomNavigationBar: pages.length < 2
          ? null
          : FloatNav(
              index: i,
              onTap: (v) => setState(() => _tab = v),
              items: [for (final p in pages) NavItem(p.$2, p.$3, ts(context, p.$1))],
            ),
    );
  }
}

// ───────────────────────── Tableau de bord ─────────────────────────

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});
  @override
  Widget build(BuildContext context) => Loader('/api/dashboard/summary/', (c, d) {
        final eff = d['effectif'];
        final abs = d['absences'];
        final imp = d['impayes'];
        if (eff == null) return ListView(children: [SizedBox(height: 380, child: emptyState(c, Icons.dashboard_outlined))]);
        final tiles = <Widget>[
          StatTile(icon: Icons.groups_rounded, label: ts(c, 'active'), value: eff['actifs'], color: Em.primary),
          StatTile(icon: Icons.class_rounded, label: ts(c, 'groups'), value: eff['sousClasses'], color: Em.accent),
          StatTile(
              icon: Icons.person_add_alt_1_rounded,
              label: ts(c, 'newReg'),
              hint: ts(c, 'newRegHint'),
              value: eff['nouvellesInscriptions'],
              color: Em.info),
          if (abs != null) StatTile(icon: Icons.event_busy_rounded, label: ts(c, 'absToday'), value: abs['total'], color: Em.danger),
        ];
        return ListView(padding: listPadding, children: [
          if (d['annee'] != null)
            Reveal(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Pill('${ts(c, 'year')}  ${d['annee']['nomFr']}', color: Em.primary, icon: Icons.calendar_today_rounded),
              ),
            ),
          const SizedBox(height: 10),
          for (var r = 0; r < tiles.length; r += 2)
            Reveal(
              index: r ~/ 2,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: tiles[r]),
                    const SizedBox(width: 10),
                    Expanded(child: r + 1 < tiles.length ? tiles[r + 1] : const SizedBox()),
                  ]),
                ),
              ),
            ),
          if (imp != null)
            Reveal(
              index: 3,
              child: SoftCard(
                accent: Em.warning,
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  const IconBadge(Icons.payments_rounded, color: Em.warning, size: 48),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(ts(c, 'unpaid'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Em.ink)),
                      const SizedBox(height: 2),
                      Text('${imp['eleves']} ${ts(c, 'unpaidPupils')}', style: const TextStyle(fontSize: 13, color: Em.ink3)),
                    ]),
                  ),
                  Text('${(imp['total'] as num).round()}',
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Em.warning)),
                ]),
              ),
            ),
        ]);
      });
}

// ───────────────────────── Classes ─────────────────────────

class ClassesTab extends StatelessWidget {
  const ClassesTab({super.key});
  @override
  Widget build(BuildContext context) => Loader('/api/communication/classes/', (c, d) {
        final list = d as List;
        final ar = isAr(c);
        if (list.isEmpty) return ListView(children: [SizedBox(height: 380, child: emptyState(c, Icons.groups_outlined))]);
        return ListView(padding: listPadding, children: [
          for (var i = 0; i < list.length; i++)
            Reveal(
              index: i,
              child: SoftCard(
                onTap: () => Navigator.of(c).push(MaterialPageRoute(
                    builder: (_) => ClassScreen(id: list[i]['id'] as int, name: ar ? list[i]['classeAr'] : list[i]['classeFr']))),
                child: Row(children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(shape: BoxShape.circle, gradient: Em.goldGradient),
                    child: const Icon(Icons.groups_rounded, color: Em.deep, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(ar ? list[i]['classeAr'] : list[i]['classeFr'],
                        style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: Em.ink)),
                  ),
                  Icon(ar ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: Em.ink3),
                ]),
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

  Widget _action(BuildContext c, IconData icon, String title, String hint, Gradient g, Widget page) => Reveal(
        child: GestureDetector(
          onTap: () => Navigator.of(c).push(MaterialPageRoute(builder: (_) => page)),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: g, borderRadius: BorderRadius.circular(22), boxShadow: Em.shadow(.12)),
            child: Row(children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), borderRadius: BorderRadius.circular(18)),
                child: Icon(icon, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 3),
                  Text(hint, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: .82))),
                ]),
              ),
              Icon(isAr(c) ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: Colors.white),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: gradAppBar(name),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          _action(context, Icons.fact_check_rounded, ts(context, 'roll'), '${ts(context, 'rollHint')}  •  ${_today()}',
              const LinearGradient(colors: [Em.light, Em.dark], begin: Alignment.topRight, end: Alignment.bottomLeft),
              RollScreen(classId: id)),
          _action(context, Icons.rate_review_rounded, ts(context, 'remark'), ts(context, 'remarkHint'),
              const LinearGradient(colors: [Em.gold, Color(0xFF9C6212)], begin: Alignment.topRight, end: Alignment.bottomLeft),
              RemarkFormScreen(classId: id)),
        ]),
      );
}

// ───────────────────────── Appel ─────────────────────────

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
    final ar = isAr(context);
    final presents = rows?.where((r) => r['present'] == true).length ?? 0;
    return Scaffold(
      appBar: gradAppBar(ts(context, 'roll')),
      body: _error != null
          ? (_error == 'noaccess'
              ? EmptyView(icon: Icons.lock_outline_rounded, text: ts(context, 'noaccess'))
              : ErrorView(text: t(context, 'neterr'), retry: t(context, 'retry'), onRetry: () => Navigator.pop(context)))
          : rows == null
              ? const SkeletonList()
              : ListView(padding: listPadding, children: [
                  Row(children: [
                    Expanded(child: StatTile(icon: Icons.check_circle_rounded, label: ts(context, 'presentCap'), value: presents, color: Em.success)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: StatTile(
                            icon: Icons.cancel_rounded, label: t(context, 'absences'), value: rows.length - presents, color: Em.danger)),
                  ]),
                  const SizedBox(height: 8),
                  for (var i = 0; i < rows.length; i++) _row(rows[i], ar, i),
                ]),
      bottomNavigationBar: rows == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                      : const Icon(Icons.check_rounded),
                  label: Text(ts(context, 'save')),
                ),
              ),
            ),
    );
  }

  Widget _row(Map r, bool ar, int i) {
    final present = r['present'] == true;
    final name = (ar ? r['eleve']['nomCompletAr'] : r['eleve']['nomCompletFr']) as String;
    final col = present ? Em.success : Em.danger;
    return SoftCard(
      accent: col,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      onTap: () => setState(() => r['present'] = !present),
      child: Row(children: [
        Avatar(name, size: 42, bg: col.withValues(alpha: .14)),
        const SizedBox(width: 12),
        Expanded(child: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Em.ink))),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(present ? Icons.check_rounded : Icons.close_rounded, size: 16, color: Colors.white),
            const SizedBox(width: 4),
            Text(present ? ts(context, 'present') : t(context, 'absent'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────────────── Remarque ─────────────────────────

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
    Api.get('/api/absences/absences/appel/?sousClasse=${widget.classId}&date=${_today()}').then((d) {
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

  static const _types = {
    'FELICITATION': (Icons.emoji_events_rounded, Em.success),
    'OBSERVATION': (Icons.sticky_note_2_rounded, Em.info),
    'AVERTISSEMENT': (Icons.warning_amber_rounded, Em.danger),
  };

  @override
  Widget build(BuildContext context) {
    final ar = isAr(context);
    return Scaffold(
      appBar: gradAppBar(ts(context, 'remark')),
      body: _pupils == null
          ? const SkeletonList()
          : ListView(padding: const EdgeInsets.all(18), children: [
              DropdownButtonFormField<int>(
                isExpanded: true,
                decoration: InputDecoration(labelText: ts(context, 'pupil'), prefixIcon: const Icon(Icons.person_outline_rounded)),
                items: [
                  for (final p in _pupils!)
                    DropdownMenuItem(
                        value: p['id'] as int,
                        child: Text(ar ? p['nomCompletAr'] : p['nomCompletFr'], overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() => _pupil = v),
              ),
              const SizedBox(height: 16),
              Text(ts(context, 'type'), style: const TextStyle(fontWeight: FontWeight.w800, color: Em.ink2)),
              const SizedBox(height: 8),
              Row(children: [
                for (final e in _types.entries)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _type = e.key),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _type == e.key ? e.value.$2 : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: _type == e.key ? e.value.$2 : Em.line),
                          ),
                          child: Column(children: [
                            Icon(e.value.$1, color: _type == e.key ? Colors.white : e.value.$2),
                            const SizedBox(height: 4),
                            Text(t(context, e.key),
                                style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: _type == e.key ? Colors.white : Em.ink2)),
                          ]),
                        ),
                      ),
                    ),
                  ),
              ]),
              const SizedBox(height: 16),
              TextField(
                controller: _text,
                maxLines: 6,
                decoration: InputDecoration(labelText: ts(context, 'content'), alignLabelWithHint: true),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.send_rounded, size: 20),
                label: Text(ts(context, 'save')),
              ),
            ]),
    );
  }
}

// ───────────────────────── Publication ─────────────────────────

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
    FocusScope.of(context).unfocus();
    if (_title.text.trim().isEmpty || _body.text.trim().isEmpty) {
      _toast(context, ts(context, 'fillAll'));
      return;
    }
    setState(() => _saving = true);
    try {
      await Api.post('/api/communication/actualites/', body: {
        'titre': _title.text.trim(),
        'contenu': _body.text.trim(),
        if (_target != null) 'sousClasse': _target,
      });
      _title.clear();
      _body.clear();
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (c) => AlertDialog(
            icon: const Icon(Icons.check_circle_rounded, color: Em.success, size: 44),
            content: Text(ts(c, 'sent'), textAlign: TextAlign.center),
            actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
          ),
        );
      }
    } catch (_) {
      if (mounted) _toast(context, ts(context, 'failed'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = isAr(context);
    return ListView(padding: listPadding, children: [
      Reveal(
        child: Row(children: [
          const IconBadge(Icons.campaign_rounded, color: Em.accent, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ts(context, 'publish'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Em.ink)),
              Text(ts(context, 'publishSub'), style: const TextStyle(fontSize: 13, color: Em.ink3)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      TextField(
          controller: _title,
          decoration: InputDecoration(labelText: ts(context, 'pTitle'), prefixIcon: const Icon(Icons.title_rounded))),
      const SizedBox(height: 12),
      TextField(
          controller: _body,
          maxLines: 6,
          decoration: InputDecoration(labelText: ts(context, 'pBody'), alignLabelWithHint: true)),
      const SizedBox(height: 12),
      DropdownButtonFormField<int?>(
        isExpanded: true,
        decoration: InputDecoration(labelText: ts(context, 'target'), prefixIcon: const Icon(Icons.groups_2_outlined)),
        initialValue: _target,
        items: [
          DropdownMenuItem<int?>(value: null, child: Text(ts(context, 'allSchool'))),
          for (final k in _classes)
            DropdownMenuItem<int?>(value: k['id'] as int, child: Text(ar ? k['classeAr'] : k['classeFr'])),
        ],
        onChanged: (v) => setState(() => _target = v),
      ),
      const SizedBox(height: 20),
      FilledButton.icon(
        onPressed: _saving ? null : _send,
        icon: const Icon(Icons.send_rounded, size: 20),
        label: Text(ts(context, 'publish')),
      ),
    ]);
  }
}
