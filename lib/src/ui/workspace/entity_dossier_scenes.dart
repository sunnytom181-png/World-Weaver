import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/entity_dossier_projection.dart';
import '../../domain/appearance.dart';
import '../../domain/models.dart';
import '../../localization/app_locale.dart';
import '../motion.dart';
import '../visual_asset_dialog.dart';
import '../world_weaver_theme.dart';

class EntityDossierScene extends StatelessWidget {
  const EntityDossierScene({
    super.key,
    required this.projection,
    required this.entity,
    required this.portrait,
    required this.portraitBinding,
    required this.factionNames,
    required this.stateValues,
    required this.onClose,
    required this.onAction,
  });

  final EntityDossierProjection projection;
  final WorldEntity entity;
  final AttachmentRecord? portrait;
  final VisualAssetBindingRecord? portraitBinding;
  final List<String> factionNames;
  final Map<String, Object?> stateValues;
  final VoidCallback onClose;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final themeId = WorldWeaverThemeScope.profileOf(context).themeId;
    final compact = MediaQuery.sizeOf(context).width < 720;
    final content = switch (themeId) {
      WorldWeaverThemeId.atlasParchment => _AtlasEntityDossier(
        data: this,
        compact: compact,
      ),
      WorldWeaverThemeId.midnightChronicle => _MidnightEntityDossier(
        data: this,
        compact: compact,
      ),
      WorldWeaverThemeId.kineticEditorial => _KineticEntityDossier(
        data: this,
        compact: compact,
      ),
      WorldWeaverThemeId.illuminatedCodex => _CodexEntityDossier(
        data: this,
        compact: compact,
      ),
    };
    return _DossierSceneEntrance(themeId: themeId, child: content);
  }
}

class _AtlasEntityDossier extends StatelessWidget {
  const _AtlasEntityDossier({required this.data, required this.compact});

  final EntityDossierScene data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final mapPanel = Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/themes/atlas-world-map.png', fit: BoxFit.cover),
        const ColoredBox(color: Color(0x5C193526)),
        Positioned(
          left: 26,
          top: 24,
          right: 26,
          child: Row(
            children: [
              const Expanded(
                child: _SceneLabel(label: '角色位置与影响域', color: Color(0xFFFFE7BA)),
              ),
              _CloseButton(onPressed: data.onClose, dark: true),
            ],
          ),
        ),
        Align(
          alignment: const Alignment(0.08, 0.1),
          child: Container(
            width: compact ? 164 : 230,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xEAF6F0E3),
              border: Border.all(color: const Color(0xFFCB9851), width: 2),
              boxShadow: const [
                BoxShadow(color: Color(0x66000000), blurRadius: 22),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DossierPortrait(
                  data: data,
                  height: compact ? 180 : 280,
                  borderRadius: 0,
                ),
                const SizedBox(height: 10),
                AppText(
                  data.projection.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF1C271E),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                AppText(
                  data.projection.typeName,
                  style: const TextStyle(color: Color(0xFF6E5B3E)),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 26,
          right: 26,
          bottom: 24,
          child: _MapReferenceLine(
            references: data.projection.mapReferences,
            color: const Color(0xFFFFE7BA),
          ),
        ),
      ],
    );
    final dossier = Container(
      color: const Color(0xFFF7F0E3),
      padding: EdgeInsets.fromLTRB(
        compact ? 20 : 34,
        compact ? 24 : 34,
        compact ? 20 : 34,
        24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (compact)
            Align(
              alignment: Alignment.centerRight,
              child: _CloseButton(onPressed: data.onClose),
            ),
          _SceneLabel(
            label:
                '${data.projection.branchName} · ${data.projection.worldTime}',
            color: const Color(0xFF2D6040),
          ),
          const SizedBox(height: 7),
          AppText(
            data.projection.name,
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: compact ? 38 : 52,
              height: 1.02,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF161B16),
            ),
          ),
          const SizedBox(height: 10),
          AppText(
            data.projection.summary.isEmpty
                ? '暂无简介，点击编辑资料补充这个人物或国家的故事。'
                : data.projection.summary,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(height: 1.55, color: Color(0xFF595B50)),
          ),
          const SizedBox(height: 18),
          _AtlasInfoGrid(data: data, compact: compact),
          const SizedBox(height: 14),
          _PaperSection(
            title: '当前目标',
            child: _GoalList(
              goals: data.projection.currentGoals,
              empty: '尚未记录明确目标。',
              color: const Color(0xFF27362A),
            ),
          ),
          const SizedBox(height: 12),
          _PaperSection(
            title: '最近事件与因果',
            child: _EventList(
              events: data.projection.recentEvents,
              color: const Color(0xFF27362A),
              accent: const Color(0xFF2D6040),
            ),
          ),
          const Spacer(),
          _DossierActionBar(
            onAction: data.onAction,
            foreground: const Color(0xFF193222),
            primary: const Color(0xFF285638),
            compact: compact,
          ),
        ],
      ),
    );
    return _SceneFrame(
      background: const Color(0xFFF2E9D7),
      child: compact
          ? ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(height: 410, child: mapPanel),
                SizedBox(height: 1060, child: dossier),
              ],
            )
          : Row(
              children: [
                Expanded(flex: 43, child: mapPanel),
                Expanded(flex: 57, child: dossier),
              ],
            ),
    );
  }
}

class _MidnightEntityDossier extends StatelessWidget {
  const _MidnightEntityDossier({required this.data, required this.compact});

  final EntityDossierScene data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scene = Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/themes/atlas-world-map.png', fit: BoxFit.cover),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xF2081921), Color(0xB5081921), Color(0xE8051118)],
              stops: [0, 0.56, 1],
            ),
          ),
        ),
        Positioned(
          right: compact ? 0 : 42,
          top: compact ? 74 : 22,
          bottom: compact ? 330 : 82,
          width: compact ? 245 : 430,
          child: _DossierPortrait(
            data: data,
            height: double.infinity,
            borderRadius: 0,
          ),
        ),
        Positioned(
          top: 24,
          left: 28,
          right: 28,
          child: Row(
            children: [
              _SceneLabel(
                label: '暗夜编年 · ${data.projection.typeName}',
                color: const Color(0xFF54D6CB),
              ),
              const Spacer(),
              _CloseButton(onPressed: data.onClose, dark: true),
            ],
          ),
        ),
        Positioned(
          left: compact ? 24 : 48,
          top: compact ? 108 : 150,
          right: compact ? 94 : 490,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SceneLabel(
                label: '${data.projection.branchName} · 当前视角',
                color: const Color(0xFFE8A83C),
              ),
              const SizedBox(height: 10),
              AppText(
                data.projection.name,
                maxLines: 2,
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'serif',
                  fontSize: compact ? 40 : 62,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  shadows: const [Shadow(color: Colors.black, blurRadius: 18)],
                ),
              ),
              const SizedBox(height: 14),
              if (!compact)
                AppText(
                  data.projection.summary,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFB7C8CB),
                    height: 1.55,
                    fontSize: 16,
                  ),
                ),
            ],
          ),
        ),
        Positioned(
          left: compact ? 18 : 48,
          right: compact ? 18 : 480,
          bottom: compact ? 170 : 188,
          child: _DarkGlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SceneLabel(label: '目标与世界状态', color: Color(0xFFE8A83C)),
                const SizedBox(height: 10),
                _GoalList(
                  goals: data.projection.currentGoals,
                  empty: '此人尚未公开目标。',
                  color: Colors.white,
                ),
                const SizedBox(height: 14),
                _MetricBars(
                  metrics: data.projection.metrics,
                  foreground: const Color(0xFFDCE9EB),
                  accent: const Color(0xFF53D1C8),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 28,
          right: 28,
          bottom: compact ? 92 : 104,
          child: _RelationArcStrip(
            relations: data.projection.relations,
            foreground: const Color(0xFFDDE8EA),
            accent: const Color(0xFF54D6CB),
            danger: const Color(0xFFFF5540),
          ),
        ),
        Positioned(
          left: 28,
          right: 28,
          bottom: 20,
          child: _DossierActionBar(
            onAction: data.onAction,
            foreground: Colors.white,
            primary: const Color(0xFFB97822),
            compact: compact,
            dark: true,
          ),
        ),
      ],
    );
    return _SceneFrame(background: const Color(0xFF06141B), child: scene);
  }
}

class _KineticEntityDossier extends StatelessWidget {
  const _KineticEntityDossier({required this.data, required this.compact});

  final EntityDossierScene data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _SceneFrame(
        background: const Color(0xFFF4F1E9),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 510,
                child: _KineticHero(data: data, compact: true),
              ),
              _KineticIntel(data: data, compact: true),
              _KineticEventRail(data: data),
              Padding(
                padding: const EdgeInsets.all(14),
                child: _DossierActionBar(
                  onAction: data.onAction,
                  foreground: const Color(0xFF101210),
                  primary: const Color(0xFF153CFF),
                  compact: true,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return _SceneFrame(
      background: const Color(0xFFF4F1E9),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(flex: 76, child: _KineticHero(data: data)),
                SizedBox(width: 300, child: _KineticIntel(data: data)),
              ],
            ),
          ),
          SizedBox(height: 150, child: _KineticEventRail(data: data)),
          SizedBox(
            height: 72,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: _DossierActionBar(
                onAction: data.onAction,
                foreground: const Color(0xFF101210),
                primary: const Color(0xFF153CFF),
                compact: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KineticHero extends StatelessWidget {
  const _KineticHero({required this.data, this.compact = false});

  final EntityDossierScene data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFF153CFF)),
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: compact ? 34 : 110,
          child: const ColoredBox(color: Color(0xFF101210)),
        ),
        Positioned(
          right: compact ? -18 : 8,
          top: 0,
          bottom: 0,
          width: compact ? 310 : 470,
          child: _DossierPortrait(
            data: data,
            height: double.infinity,
            borderRadius: 0,
          ),
        ),
        Positioned(
          left: compact ? 34 : 80,
          top: compact ? 22 : 48,
          right: compact ? 18 : 420,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SceneLabel(
                label: '${data.projection.typeName} / DOSSIER',
                color: const Color(0xFFD9FF00),
              ),
              const SizedBox(height: 14),
              AppText(
                data.projection.name,
                maxLines: compact ? 2 : 3,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 43 : 76,
                  height: 0.88,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                color: const Color(0xFF101210),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: AppText(
                  '当前分支：${data.projection.branchName}',
                  style: const TextStyle(
                    color: Color(0xFFD9FF00),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: compact ? 44 : 80,
          right: compact ? 18 : 430,
          bottom: compact ? 26 : 38,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SceneLabel(label: '当前目标', color: Color(0xFFD9FF00)),
              const SizedBox(height: 7),
              _GoalList(
                goals: data.projection.currentGoals,
                empty: '尚未记录目标',
                color: Colors.white,
                maxItems: 1,
              ),
            ],
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: _CloseButton(onPressed: data.onClose, dark: true),
        ),
      ],
    );
  }
}

class _KineticIntel extends StatelessWidget {
  const _KineticIntel({required this.data, this.compact = false});

  final EntityDossierScene data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final publicFields = data.projection.fields
        .where((field) => field.disclosure == DisclosureTier.public)
        .toList(growable: false);
    final hiddenFields = data.projection.fields
        .where((field) => field.disclosure != DisclosureTier.public)
        .toList(growable: false);
    return Container(
      color: const Color(0xFFF4F1E9),
      padding: EdgeInsets.all(compact ? 18 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        children: [
          const _SceneLabel(label: '公开情报 / PUBLIC', color: Color(0xFF285638)),
          const SizedBox(height: 14),
          _FieldRows(fields: publicFields, color: const Color(0xFF171917)),
          const SizedBox(height: 18),
          const Divider(color: Color(0xFFFF3B24)),
          const _SceneLabel(label: '秘密情报 / SECRET', color: Color(0xFFFF3B24)),
          const SizedBox(height: 12),
          _FieldRows(fields: hiddenFields, color: const Color(0xFF2B2B28)),
          const SizedBox(height: 18),
          if (!compact) const Spacer(),
          _RelationList(
            relations: data.projection.relations,
            foreground: const Color(0xFF111311),
            positive: const Color(0xFF008A7D),
            danger: const Color(0xFFFF3B24),
          ),
        ],
      ),
    );
  }
}

class _KineticEventRail extends StatelessWidget {
  const _KineticEventRail({required this.data});

  final EntityDossierScene data;

  @override
  Widget build(BuildContext context) {
    final events = data.projection.recentEvents.take(5).toList();
    return Container(
      color: const Color(0xFF101210),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SceneLabel(label: '最近事件链 · 因果脉络', color: Colors.white),
          const SizedBox(height: 10),
          SizedBox(
            height: 90,
            child: events.isEmpty
                ? const Center(
                    child: AppText(
                      '还没有相关事件',
                      style: TextStyle(color: Color(0xFFB5B9B5)),
                    ),
                  )
                : Row(
                    children: [
                      for (var i = 0; i < events.length; i++) ...[
                        Expanded(
                          child: _EditorialEventCard(
                            event: events[i],
                            index: i,
                          ),
                        ),
                        if (i < events.length - 1)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Icon(
                              Icons.arrow_forward,
                              color: Color(0xFFD9FF00),
                              size: 16,
                            ),
                          ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _CodexEntityDossier extends StatelessWidget {
  const _CodexEntityDossier({required this.data, required this.compact});

  final EntityDossierScene data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final left = _CodexRelationsPage(data: data, compact: compact);
    final right = _CodexClaimPage(data: data, compact: compact);
    return _SceneFrame(
      background: const Color(0xFF1B120A),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/themes/illuminated-codex-spread.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: compact
            ? ListView(
                padding: const EdgeInsets.fromLTRB(24, 54, 24, 34),
                children: [right, const SizedBox(height: 36), left],
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(74, 58, 70, 54),
                child: Row(
                  children: [
                    Expanded(child: left),
                    const SizedBox(width: 56),
                    Expanded(child: right),
                  ],
                ),
              ),
      ),
    );
  }
}

class _CodexRelationsPage extends StatelessWidget {
  const _CodexRelationsPage({required this.data, required this.compact});

  final EntityDossierScene data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final relations = data.projection.relations.take(6).toList();
    return SizedBox(
      height: compact ? 640 : double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            '${data.projection.name}关系谱',
            style: TextStyle(
              color: const Color(0xFF3A2815),
              fontFamily: 'serif',
              fontSize: compact ? 34 : 42,
              fontWeight: FontWeight.w800,
            ),
          ),
          AppText(
            '${data.projection.worldTime} · 见证与秘密之书',
            style: const TextStyle(color: Color(0xFF856C47)),
          ),
          const SizedBox(height: 28),
          Align(
            child: _CodexNode(
              label: data.projection.name,
              portrait: _DossierPortrait(
                data: data,
                height: 112,
                borderRadius: 0,
              ),
              emphasized: true,
            ),
          ),
          Container(
            height: 42,
            alignment: Alignment.center,
            child: Container(width: 1, color: const Color(0xFF7E5E2C)),
          ),
          Expanded(
            child: relations.isEmpty
                ? const Center(child: AppText('尚未建立关系'))
                : GridView.count(
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: compact ? 2 : 3,
                    childAspectRatio: 1.08,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    children: [
                      for (final relation in relations)
                        _CodexNode(
                          label: relation.otherName,
                          subtitle: relation.type,
                          portrait: const Icon(
                            Icons.person_outline,
                            color: Color(0xFF174E8D),
                            size: 36,
                          ),
                        ),
                    ],
                  ),
          ),
          _MapReferenceLine(
            references: data.projection.mapReferences,
            color: const Color(0xFF174E8D),
          ),
        ],
      ),
    );
  }
}

class _CodexClaimPage extends StatelessWidget {
  const _CodexClaimPage({required this.data, required this.compact});

  final EntityDossierScene data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: compact ? 720 : double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: compact ? 126 : 148,
                child: _DossierPortrait(
                  data: data,
                  height: compact ? 168 : 196,
                  borderRadius: 0,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      '当前人物',
                      style: TextStyle(color: Color(0xFF80643E)),
                    ),
                    AppText(
                      data.projection.name,
                      style: TextStyle(
                        color: const Color(0xFF352313),
                        fontFamily: 'serif',
                        fontSize: compact ? 28 : 38,
                        height: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AppText(
                      data.projection.summary,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF5B4934),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              _CloseButton(onPressed: data.onClose),
            ],
          ),
          const SizedBox(height: 16),
          _CodexBox(
            color: const Color(0xFF174E8D),
            title: '你的主张（Claim）',
            child: _GoalList(
              goals: data.projection.currentGoals,
              empty: '尚未记录主张。',
              color: const Color(0xFF4A3824),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _CodexBox(
                  color: const Color(0xFF2E7145),
                  title: '盟友与支持',
                  child: _RelationNames(
                    relations: data.projection.relations
                        .where((relation) => !_relationIsDanger(relation))
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CodexBox(
                  color: const Color(0xFF9B312C),
                  title: '怀疑与反对',
                  child: _RelationNames(
                    relations: data.projection.relations
                        .where(_relationIsDanger)
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _CodexBox(
            color: const Color(0xFF2E7145),
            title: '最近事件',
            child: _EventList(
              events: data.projection.recentEvents,
              color: const Color(0xFF4A3824),
              accent: const Color(0xFF2E7145),
              maxItems: 2,
            ),
          ),
          const Spacer(),
          _DossierActionBar(
            onAction: data.onAction,
            foreground: const Color(0xFF352313),
            primary: const Color(0xFF174E8D),
            compact: compact,
          ),
        ],
      ),
    );
  }
}

class _SceneFrame extends StatelessWidget {
  const _SceneFrame({required this.background, required this.child});

  final Color background;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final compact = screen.width < 720;
    return Material(
      color: background,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(compact ? 0 : 16),
      child: SizedBox(
        width: compact ? screen.width : screen.width.clamp(900, 1320),
        height: compact ? screen.height : screen.height.clamp(680, 860),
        child: child,
      ),
    );
  }
}

class _DossierPortrait extends StatelessWidget {
  const _DossierPortrait({
    required this.data,
    required this.height,
    required this.borderRadius,
  });

  final EntityDossierScene data;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final attachment = data.portrait;
    final binding = data.portraitBinding;
    if (attachment == null || binding == null) {
      return InkWell(
        onTap: () => data.onAction('visual'),
        child: Container(
          height: height.isFinite ? height : null,
          decoration: BoxDecoration(
            color: const Color(0xFF24332D),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add_photo_alternate_outlined,
                  color: Colors.white,
                  size: 36,
                ),
                SizedBox(height: 8),
                AppText('上传人物或国家图片', style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
      );
    }
    return SizedBox(
      height: height.isFinite ? height : null,
      child: VisualAssetPreview(
        attachment: attachment,
        presentation: visualAssetPresentationFromBinding(binding),
        borderRadius: borderRadius,
      ),
    );
  }
}

class _AtlasInfoGrid extends StatelessWidget {
  const _AtlasInfoGrid({required this.data, required this.compact});

  final EntityDossierScene data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final relationText = data.projection.relations.isEmpty
        ? '尚未建立主要关系'
        : data.projection.relations
              .take(3)
              .map((item) => '${item.type} · ${item.otherName}')
              .join('\n');
    final factions = data.factionNames.isEmpty
        ? '尚未加入阵营'
        : data.factionNames.join(' · ');
    final cards = [
      _PaperSection(
        title: '关键指标',
        child: _MetricBars(
          metrics: Map.fromEntries(data.projection.metrics.entries.take(2)),
        ),
      ),
      _PaperSection(title: '阵营归属', child: AppText(factions, maxLines: 3)),
      _PaperSection(title: '主要关系', child: AppText(relationText, maxLines: 4)),
      _PaperSection(
        title: '状态字段',
        child: AppText(
          data.stateValues.isEmpty ? '尚未填写状态字段' : _compactMap(data.stateValues),
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ];
    if (compact) {
      return Column(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            cards[i],
            if (i < cards.length - 1) const SizedBox(height: 10),
          ],
        ],
      );
    }
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.65,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      children: cards,
    );
  }
}

class _PaperSection extends StatelessWidget {
  const _PaperSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0x70FFFFFF),
        border: Border.all(color: const Color(0xFFD7C8AE)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _DarkGlassPanel extends StatelessWidget {
  const _DarkGlassPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xBD06151D),
        border: Border.all(color: const Color(0x553DD0C7)),
      ),
      child: child,
    );
  }
}

class _MetricBars extends StatelessWidget {
  const _MetricBars({
    required this.metrics,
    this.foreground = const Color(0xFF2A302A),
    this.accent = const Color(0xFF2D6040),
  });

  final Map<String, num> metrics;
  final Color foreground;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (metrics.isEmpty) {
      return AppText('暂无可量化指标', style: TextStyle(color: foreground));
    }
    return Column(
      children: [
        for (final metric in metrics.entries.take(4))
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              children: [
                SizedBox(
                  width: 72,
                  child: AppText(
                    metric.key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: foreground),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LinearProgressIndicator(
                    value: (metric.value.toDouble() / 100).clamp(0, 1),
                    minHeight: 6,
                    color: accent,
                    backgroundColor: foreground.withValues(alpha: 0.16),
                  ),
                ),
                const SizedBox(width: 8),
                AppText(
                  '${metric.value}',
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _GoalList extends StatelessWidget {
  const _GoalList({
    required this.goals,
    required this.empty,
    required this.color,
    this.maxItems = 3,
  });

  final List<String> goals;
  final String empty;
  final Color color;
  final int maxItems;

  @override
  Widget build(BuildContext context) {
    if (goals.isEmpty) return AppText(empty, style: TextStyle(color: color));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final goal in goals.take(maxItems))
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.adjust, size: 15, color: color),
                const SizedBox(width: 7),
                Expanded(
                  child: AppText(goal, style: TextStyle(color: color)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _EventList extends StatelessWidget {
  const _EventList({
    required this.events,
    required this.color,
    required this.accent,
    this.maxItems = 3,
  });

  final List<WorldEventRecord> events;
  final Color color;
  final Color accent;
  final int maxItems;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return AppText('尚无相关事件', style: TextStyle(color: color));
    }
    return Column(
      children: [
        for (final event in events.take(maxItems))
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.only(top: 6),
                  color: accent,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: AppText(
                    event.publicNarrative.trim().isEmpty
                        ? event.eventType
                        : event.publicNarrative,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: color),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FieldRows extends StatelessWidget {
  const _FieldRows({required this.fields, required this.color});

  final List<EntityDossierField> fields;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (fields.isEmpty) return AppText('暂无字段', style: TextStyle(color: color));
    return Column(
      children: [
        for (final field in fields.take(5))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: AppText(
                    field.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: color),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: AppText(
                    '${field.value}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: color, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _RelationList extends StatelessWidget {
  const _RelationList({
    required this.relations,
    required this.foreground,
    required this.positive,
    required this.danger,
  });

  final List<EntityDossierRelation> relations;
  final Color foreground;
  final Color positive;
  final Color danger;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF242723),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            '盟友与关系',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 9),
          if (relations.isEmpty)
            const AppText('尚未建立关系', style: TextStyle(color: Color(0xFFB6BBB6)))
          else
            for (final relation in relations.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  children: [
                    Expanded(
                      child: AppText(
                        relation.otherName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    AppText(
                      relation.type,
                      style: TextStyle(
                        color: _relationIsDanger(relation) ? danger : positive,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _RelationArcStrip extends StatelessWidget {
  const _RelationArcStrip({
    required this.relations,
    required this.foreground,
    required this.accent,
    required this.danger,
  });

  final List<EntityDossierRelation> relations;
  final Color foreground;
  final Color accent;
  final Color danger;

  @override
  Widget build(BuildContext context) {
    final items = relations.take(4).toList();
    return SizedBox(
      height: 64,
      child: items.isEmpty
          ? Align(
              alignment: Alignment.centerLeft,
              child: AppText('关系网络尚为空', style: TextStyle(color: foreground)),
            )
          : Stack(
              children: [
                Positioned(
                  left: 22,
                  right: 22,
                  top: 20,
                  child: Container(
                    height: 1,
                    color: accent.withValues(alpha: 0.7),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (final relation in items)
                      Expanded(
                        child: Column(
                          children: [
                            Container(
                              width: 17,
                              height: 17,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B2732),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _relationIsDanger(relation)
                                      ? danger
                                      : accent,
                                  width: 2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            AppText(
                              relation.otherName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: foreground, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _DossierActionBar extends StatelessWidget {
  const _DossierActionBar({
    required this.onAction,
    required this.foreground,
    required this.primary,
    required this.compact,
    this.dark = false,
  });

  final ValueChanged<String> onAction;
  final Color foreground;
  final Color primary;
  final bool compact;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final actions = [
      ('visual', Icons.add_photo_alternate_outlined, '图片'),
      ('model', Icons.smart_toy_outlined, '模型'),
      ('edit', Icons.edit_outlined, '编辑'),
      ('enrich', Icons.auto_awesome_outlined, 'AI 丰富'),
      ('delete', Icons.delete_outline, '删除'),
    ];
    if (compact) {
      return Wrap(
        spacing: 7,
        runSpacing: 7,
        children: [
          for (final action in actions)
            _ActionButton(
              action: action.$1,
              icon: action.$2,
              label: action.$3,
              onAction: onAction,
              foreground: action.$1 == 'delete'
                  ? const Color(0xFFC83A2D)
                  : foreground,
              primary: primary,
              filled: action.$1 == 'visual',
              dark: dark,
            ),
        ],
      );
    }
    return Row(
      children: [
        for (var index = 0; index < actions.length; index++) ...[
          Expanded(
            child: _ActionButton(
              action: actions[index].$1,
              icon: actions[index].$2,
              label: actions[index].$3,
              onAction: onAction,
              foreground: actions[index].$1 == 'delete'
                  ? const Color(0xFFC83A2D)
                  : foreground,
              primary: primary,
              filled: index == 0,
              dark: dark,
            ),
          ),
          if (index < actions.length - 1) const SizedBox(width: 7),
        ],
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.action,
    required this.icon,
    required this.label,
    required this.onAction,
    required this.foreground,
    required this.primary,
    required this.filled,
    required this.dark,
  });

  final String action;
  final IconData icon;
  final String label;
  final ValueChanged<String> onAction;
  final Color foreground;
  final Color primary;
  final bool filled;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      key: ValueKey('entity-dossier-action-$action'),
      onPressed: () => onAction(action),
      style: FilledButton.styleFrom(
        backgroundColor: filled
            ? primary
            : dark
            ? const Color(0xC3162B34)
            : const Color(0xA8F7F3E9),
        foregroundColor: filled ? Colors.white : foreground,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        shape: const RoundedRectangleBorder(),
      ),
      icon: Icon(icon, size: 18),
      label: AppText(label, maxLines: 1),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onPressed, this.dark = false});

  final VoidCallback onPressed;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      key: const ValueKey('entity-dossier-close'),
      tooltip: '关闭档案',
      onPressed: onPressed,
      style: IconButton.styleFrom(
        foregroundColor: dark ? Colors.white : const Color(0xFF1B261E),
        backgroundColor: dark
            ? const Color(0x8011242C)
            : const Color(0xDDF7F0E4),
      ),
      icon: const Icon(Icons.close),
    );
  }
}

class _SceneLabel extends StatelessWidget {
  const _SceneLabel({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppText(
      label.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.7,
      ),
    );
  }
}

class _MapReferenceLine extends StatelessWidget {
  const _MapReferenceLine({required this.references, required this.color});

  final List<EntityDossierMapReference> references;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final label = references.isEmpty
        ? '未标注地图位置'
        : references
              .take(2)
              .map((item) => '${item.mapName} · ${item.featureLabel}')
              .join('  /  ');
    return Row(
      children: [
        Icon(Icons.location_on_outlined, color: color, size: 18),
        const SizedBox(width: 7),
        Expanded(
          child: AppText(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _EditorialEventCard extends StatelessWidget {
  const _EditorialEventCard({required this.event, required this.index});

  final WorldEventRecord event;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        border: Border.all(
          color: index == 4 ? const Color(0xFFFF3B24) : const Color(0xFF4A4E49),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            '0${index + 1}',
            style: const TextStyle(
              color: Color(0xFFFF3B24),
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          AppText(
            event.publicNarrative.trim().isEmpty
                ? event.eventType
                : event.publicNarrative,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _CodexNode extends StatelessWidget {
  const _CodexNode({
    required this.label,
    required this.portrait,
    this.subtitle,
    this.emphasized = false,
  });

  final String label;
  final String? subtitle;
  final Widget portrait;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: emphasized ? 142 : null,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0x7AF7E8C8),
        border: Border.all(
          color: emphasized ? const Color(0xFFB77B16) : const Color(0xFF9B7B4A),
          width: emphasized ? 2 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: emphasized ? 112 : 50,
            child: Center(child: portrait),
          ),
          const SizedBox(height: 6),
          AppText(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF3A2815),
              fontWeight: FontWeight.w800,
            ),
          ),
          if (subtitle != null)
            AppText(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF826B49), fontSize: 11),
            ),
        ],
      ),
    );
  }
}

class _CodexBox extends StatelessWidget {
  const _CodexBox({
    required this.color,
    required this.title,
    required this.child,
  });

  final Color color;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0x58FFF8E8),
        border: Border.all(color: color.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            title,
            style: TextStyle(color: color, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _RelationNames extends StatelessWidget {
  const _RelationNames({required this.relations});

  final List<EntityDossierRelation> relations;

  @override
  Widget build(BuildContext context) {
    if (relations.isEmpty) return const AppText('暂无');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final relation in relations.take(3))
          AppText(
            '□ ${relation.otherName}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}

class _DossierSceneEntrance extends StatefulWidget {
  const _DossierSceneEntrance({required this.themeId, required this.child});

  final WorldWeaverThemeId themeId;
  final Widget child;

  @override
  State<_DossierSceneEntrance> createState() => _DossierSceneEntranceState();
}

class _DossierSceneEntranceState extends State<_DossierSceneEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    final profile = WorldWeaverThemeScope.profileOf(context);
    final disabled = MediaQuery.disableAnimationsOf(context);
    _controller.duration = disabled || profile.motionLevel == MotionLevel.off
        ? Duration.zero
        : switch (profile.motionLevel) {
            MotionLevel.off => Duration.zero,
            MotionLevel.subtle => const Duration(milliseconds: 180),
            MotionLevel.standard => const Duration(milliseconds: 420),
            MotionLevel.showcase => const Duration(milliseconds: 520),
          };
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.easeOut,
    );
    final begin = switch (widget.themeId) {
      WorldWeaverThemeId.atlasParchment => const Offset(0, 0.035),
      WorldWeaverThemeId.midnightChronicle => const Offset(0.025, 0),
      WorldWeaverThemeId.kineticEditorial => const Offset(-0.045, 0),
      WorldWeaverThemeId.illuminatedCodex => const Offset(0, 0.025),
    };
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween(begin: begin, end: Offset.zero).animate(curve),
        child: widget.child,
      ),
    );
  }
}

bool _relationIsDanger(EntityDossierRelation relation) {
  final normalized = relation.type.toLowerCase();
  return normalized.contains('敌') ||
      normalized.contains('反') ||
      normalized.contains('冲突') ||
      normalized.contains('紧张') ||
      normalized.contains('hostile') ||
      normalized.contains('rival');
}

String _compactMap(Map<String, Object?> values) {
  return values.entries
      .take(5)
      .map((entry) => '${entry.key}: ${entry.value}')
      .join(' · ');
}
