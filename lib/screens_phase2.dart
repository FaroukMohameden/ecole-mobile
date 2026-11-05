import 'package:flutter/material.dart';

import 'api.dart';
import 'screens.dart';
import 'theme.dart';

String _date(dynamic iso) => (iso as String).substring(0, 10);

class NewsTab extends StatelessWidget {
  const NewsTab({super.key});
  @override
  Widget build(BuildContext context) => Loader('/api/parent/actualites/', (c, d) {
        final list = d as List;
        if (list.isEmpty) return emptyState(c);
        return ListView(padding: const EdgeInsets.all(12), children: [
          for (final a in list)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(a['titre'],
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  const SizedBox(height: 6),
                  Text(a['contenu']),
                  const SizedBox(height: 8),
                  Text(
                      '${_date(a['created_at'])}${a['auteurNom'] != null ? ' • ${a['auteurNom']}' : ''}',
                      style: const TextStyle(color: Em.ink3, fontSize: 12)),
                ]),
              ),
            ),
        ]);
      });
}

class RemarquesTab extends StatefulWidget {
  final int id;
  const RemarquesTab({super.key, required this.id});
  @override
  State<RemarquesTab> createState() => _RemarquesTabState();
}

class _RemarquesTabState extends State<RemarquesTab> {
  final _seen = <int>{};

  Color _color(String type) => switch (type) {
        'FELICITATION' => Em.success,
        'AVERTISSEMENT' => Em.danger,
        _ => Em.info,
      };

  IconData _icon(String type) => switch (type) {
        'FELICITATION' => Icons.emoji_events,
        'AVERTISSEMENT' => Icons.warning_amber,
        _ => Icons.info_outline,
      };

  @override
  Widget build(BuildContext context) =>
      Loader('/api/parent/enfants/${widget.id}/remarques/', (c, d) {
        final ar = isAr(c);
        final list = d['remarques'] as List;
        if (list.isEmpty) return emptyState(c);
        return ListView(padding: const EdgeInsets.all(12), children: [
          for (final r in list)
            Card(
              child: ListTile(
                onTap: () async {
                  if (r['lue'] == false && _seen.add(r['id'] as int)) {
                    try {
                      await Api.post('/api/parent/remarques/${r['id']}/lue/');
                    } catch (_) {}
                    setState(() => r['lue'] = true);
                  }
                },
                leading: Icon(_icon(r['type']), color: _color(r['type'])),
                title: Text(r['contenu'],
                    style: TextStyle(
                        fontWeight: r['lue'] == true ? FontWeight.normal : FontWeight.bold)),
                subtitle: Text([
                  t(c, r['type']),
                  if ((ar ? r['matiereAr'] : r['matiereFr']) != null)
                    ar ? r['matiereAr'] : r['matiereFr'],
                  if (r['auteurNom'] != null) r['auteurNom'],
                  _date(r['created_at']),
                ].join(' • ')),
              ),
            ),
        ]);
      });
}

class MoreTab extends StatelessWidget {
  final int id;
  const MoreTab({super.key, required this.id});
  @override
  Widget build(BuildContext context) {
    Widget tile(IconData icon, String key, Widget page) => Card(
          child: ListTile(
            leading: Icon(icon, color: Em.primary),
            title: Text(t(context, key)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) =>
                    Scaffold(appBar: AppBar(title: Text(t(context, key))), body: page))),
          ),
        );
    return ListView(padding: const EdgeInsets.all(12), children: [
      tile(Icons.calendar_month_outlined, 'edt', EdtTab(id: id)),
      tile(Icons.payments_outlined, 'pay', PaiementsTab(id: id)),
    ]);
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(t(context, 'notifs'))),
        body: Loader('/api/parent/notifications/', (c, d) {
          final list = d['notifications'] as List;
          if (list.isEmpty) return emptyState(c);
          return ListView(padding: const EdgeInsets.all(12), children: [
            if ((d['nonLues'] as int) > 0)
              TextButton(
                onPressed: () async {
                  await Api.post('/api/parent/notifications/');
                  if (c.mounted) Navigator.of(c).pop();
                },
                child: Text(t(c, 'markAll')),
              ),
            for (final n in list)
              Card(
                child: ListTile(
                  leading: Icon(n['type'] == 'REMARQUE' ? Icons.rate_review : Icons.campaign,
                      color: n['lue'] == true ? Em.ink3 : Em.primary),
                  title: Text(n['titre'],
                      style: TextStyle(
                          fontWeight: n['lue'] == true ? FontWeight.normal : FontWeight.bold)),
                  subtitle: Text('${n['corps']}\n${_date(n['created_at'])}'),
                ),
              ),
          ]);
        }),
      );
}
