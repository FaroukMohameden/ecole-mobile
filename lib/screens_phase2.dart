import 'package:flutter/material.dart';

import 'api.dart';
import 'screens.dart';
import 'theme.dart';
import 'widgets.dart';

String _date(dynamic iso) => (iso as String).substring(0, 10);

// ───────────────────────── Actualités ─────────────────────────

class NewsTab extends StatelessWidget {
  const NewsTab({super.key});
  @override
  Widget build(BuildContext context) => Loader('/api/parent/actualites/', (c, d) {
        final list = d as List;
        if (list.isEmpty) {
          return ListView(children: [SizedBox(height: 380, child: emptyState(c, Icons.campaign_outlined, 'noNews'))]);
        }
        return ListView(padding: listPadding, children: [
          for (var i = 0; i < list.length; i++)
            Reveal(
              index: i,
              child: SoftCard(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const IconBadge(Icons.campaign_rounded, color: Em.accent, size: 42),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        BidiText(list[i]['titre'],
                            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: Em.ink, height: 1.3)),
                        const SizedBox(height: 3),
                        Text(
                            '${_date(list[i]['created_at'])}${list[i]['auteurNom'] != null ? '  •  ${list[i]['auteurNom']}' : ''}',
                            style: const TextStyle(color: Em.ink3, fontSize: 12.5)),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  BidiText(list[i]['contenu'], style: const TextStyle(fontSize: 14.5, color: Em.ink2, height: 1.6)),
                ]),
              ),
            ),
        ]);
      });
}

// ───────────────────────── Remarques ─────────────────────────

class RemarquesTab extends StatefulWidget {
  final int id;
  const RemarquesTab({super.key, required this.id});
  @override
  State<RemarquesTab> createState() => _RemarquesTabState();
}

class _RemarquesTabState extends State<RemarquesTab> {
  final _seen = <int>{};

  static Color color(String type) => switch (type) {
        'FELICITATION' => Em.success,
        'AVERTISSEMENT' => Em.danger,
        _ => Em.info,
      };

  static IconData icon(String type) => switch (type) {
        'FELICITATION' => Icons.emoji_events_rounded,
        'AVERTISSEMENT' => Icons.warning_amber_rounded,
        _ => Icons.sticky_note_2_rounded,
      };

  @override
  Widget build(BuildContext context) => Loader('/api/parent/enfants/${widget.id}/remarques/', (c, d) {
        final ar = isAr(c);
        final list = d['remarques'] as List;
        if (list.isEmpty) {
          return ListView(children: [SizedBox(height: 380, child: emptyState(c, Icons.rate_review_outlined, 'noRemarks'))]);
        }
        return ListView(padding: listPadding, children: [
          for (var i = 0; i < list.length; i++)
            Reveal(index: i, child: _card(c, list[i], ar)),
        ]);
      });

  Widget _card(BuildContext c, Map r, bool ar) {
    final col = color(r['type']);
    final unread = r['lue'] == false;
    final matiere = ar ? r['matiereAr'] : r['matiereFr'];
    return SoftCard(
      accent: col,
      color: unread ? Color.alphaBlend(col.withValues(alpha: .04), Colors.white) : Colors.white,
      onTap: () async {
        if (r['lue'] == false && _seen.add(r['id'] as int)) {
          try {
            await Api.post('/api/parent/remarques/${r['id']}/lue/');
          } catch (_) {}
          setState(() => r['lue'] = true);
        }
      },
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Pill(t(c, r['type']), color: col, icon: icon(r['type'])),
          const Spacer(),
          if (unread) Container(width: 9, height: 9, decoration: BoxDecoration(color: col, shape: BoxShape.circle)),
          if (unread) const SizedBox(width: 8),
          Text(_date(r['created_at']), style: const TextStyle(color: Em.ink3, fontSize: 12.5)),
        ]),
        const SizedBox(height: 10),
        BidiText(r['contenu'],
            style: TextStyle(
                fontSize: 15,
                height: 1.55,
                color: Em.ink,
                fontWeight: unread ? FontWeight.w700 : FontWeight.w500)),
        if (matiere != null || r['auteurNom'] != null) ...[
          const SizedBox(height: 10),
          Row(children: [
            if (matiere != null) ...[
              const Icon(Icons.menu_book_rounded, size: 15, color: Em.ink3),
              const SizedBox(width: 4),
              Text(matiere, style: const TextStyle(fontSize: 12.5, color: Em.ink3)),
              const SizedBox(width: 12),
            ],
            if (r['auteurNom'] != null) ...[
              const Icon(Icons.person_outline_rounded, size: 15, color: Em.ink3),
              const SizedBox(width: 4),
              Expanded(child: Text(r['auteurNom'], overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: Em.ink3))),
            ],
          ]),
        ],
      ]),
    );
  }
}

// ───────────────────────── Plus ─────────────────────────

class MoreTab extends StatelessWidget {
  final int id;
  const MoreTab({super.key, required this.id});

  void _open(BuildContext c, String key, Widget page) => Navigator.of(c).push(
      MaterialPageRoute(builder: (_) => Scaffold(appBar: gradAppBar(t(c, key)), body: page)));

  Widget _service(BuildContext c, IconData icon, String key, String hint, Gradient g, Widget page) => Expanded(
        child: GestureDetector(
          onTap: () => _open(c, key, page),
          child: Container(
            height: 150,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(gradient: g, borderRadius: BorderRadius.circular(22), boxShadow: Em.shadow(.12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), borderRadius: BorderRadius.circular(15)),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              const Spacer(),
              Text(t(c, key), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 2),
              Text(t(c, hint), style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: .8))),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final ar = isAr(context);
    return ListView(padding: listPadding, children: [
      SectionTitle(t(context, 'services')),
      Reveal(
        child: Row(children: [
          _service(context, Icons.calendar_month_rounded, 'edt', 'edtHint',
              const LinearGradient(colors: [Em.light, Em.dark], begin: Alignment.topRight, end: Alignment.bottomLeft), EdtTab(id: id)),
          const SizedBox(width: 12),
          _service(context, Icons.payments_rounded, 'pay', 'payHint',
              const LinearGradient(colors: [Em.gold, Color(0xFF9C6212)], begin: Alignment.topRight, end: Alignment.bottomLeft),
              PaiementsTab(id: id)),
        ]),
      ),
      SectionTitle(t(context, 'account')),
      Reveal(
        index: 2,
        child: SoftCard(
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            Row(children: [
              const IconBadge(Icons.translate_rounded, color: Em.info),
              const SizedBox(width: 12),
              Expanded(child: Text(t(context, 'language'), style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700))),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  selectedBackgroundColor: Em.primary,
                  selectedForegroundColor: Colors.white,
                ),
                segments: const [
                  ButtonSegment(value: true, label: Text('عربي')),
                  ButtonSegment(value: false, label: Text('FR')),
                ],
                selected: {ar},
                onSelectionChanged: (_) => toggleLang(context),
              ),
            ]),
          ]),
        ),
      ),
      Reveal(
        index: 3,
        child: SoftCard(
          onTap: () => confirmLogout(context),
          child: Row(children: [
            const IconBadge(Icons.logout_rounded, color: Em.danger),
            const SizedBox(width: 12),
            Expanded(
                child: Text(t(context, 'logout'),
                    style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: Em.danger))),
            Icon(ar ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: Em.ink3),
          ]),
        ),
      ),
      const SizedBox(height: 18),
      Center(
        child: Column(children: [
          const BrandMark(size: 26, color: Em.primary100),
          const SizedBox(height: 6),
          const Text('Elmedrassa  •  v1.0', style: TextStyle(color: Em.ink3, fontSize: 12)),
        ]),
      ),
    ]);
  }
}

// ───────────────────────── Notifications ─────────────────────────

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: gradAppBar(t(context, 'notifs')),
        body: Loader('/api/parent/notifications/', (c, d) {
          final list = d['notifications'] as List;
          if (list.isEmpty) {
            return ListView(children: [SizedBox(height: 420, child: emptyState(c, Icons.notifications_none_rounded, 'noNotifs'))]);
          }
          return ListView(padding: listPadding, children: [
            if ((d['nonLues'] as int) > 0)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () async {
                    await Api.post('/api/parent/notifications/');
                    if (c.mounted) Navigator.of(c).pop();
                  },
                  icon: const Icon(Icons.done_all_rounded, size: 18),
                  label: Text(t(c, 'markAll')),
                ),
              ),
            for (var i = 0; i < list.length; i++)
              Reveal(
                index: i,
                child: SoftCard(
                  accent: list[i]['lue'] == true ? null : Em.accent,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    IconBadge(
                        switch (list[i]['type']) {
                          'REMARQUE' => Icons.rate_review_rounded,
                          'ABSENCE' => Icons.event_busy_rounded,
                          _ => Icons.campaign_rounded,
                        },
                        color: list[i]['lue'] == true
                            ? Em.ink3
                            : (list[i]['type'] == 'ABSENCE' ? Em.danger : Em.primary)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        BidiText(list[i]['titre'],
                            style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: list[i]['lue'] == true ? FontWeight.w600 : FontWeight.w800,
                                color: Em.ink)),
                        const SizedBox(height: 3),
                        BidiText('${list[i]['corps']}', style: const TextStyle(fontSize: 13.5, color: Em.ink2, height: 1.45)),
                        const SizedBox(height: 6),
                        Text(_date(list[i]['created_at']), style: const TextStyle(fontSize: 12, color: Em.ink3)),
                      ]),
                    ),
                  ]),
                ),
              ),
          ]);
        }),
      );
}
