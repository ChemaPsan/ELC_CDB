import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../state/app_store.dart';
import '../../models/debt_record.dart';
import '../../models/calendar_record.dart';
import '../../models/catalog_item_record.dart';
import 'widgets/line_item.dart';
import 'widgets/resumen_card.dart';
import '../../models/movement_record.dart';
import '../../models/profile_settings.dart';
import '../../models/savings_plan_record.dart';
import '../../models/statement_report.dart';
import '../../services/backup_transfer_service.dart';
import '../../services/catalog_image_service.dart';
import '../../services/entitlement_service.dart';
import '../../utils/app_text.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_notice.dart';
import '../../utils/money_format.dart';
import 'catalog_pdf_service.dart';
import 'statement_excel_service.dart';
import 'statement_pdf_service.dart';

part 'dashboard_details_part.dart';
part 'dashboard_movements_part.dart';
part 'dashboard_catalog_part.dart';
part 'dashboard_sales_part.dart';
part 'dashboard_monthly_part.dart';
part 'dashboard_savings_part.dart';
part 'dashboard_agenda_part.dart';

double _cdbPagePadding(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < 380) return 12;
  if (width < 700) return 16;
  return 20;
}

double _cdbPanelPadding(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < 380) return 14;
  if (width < 700) return 16;
  return 20;
}

double _cdbSheetMaxHeight(BuildContext context, [double fraction = 0.88]) =>
    MediaQuery.sizeOf(context).height * fraction;

void _showCdbNotice(
  BuildContext context,
  String message, {
  AppNoticeType type = AppNoticeType.info,
}) {
  AppNotice.show(context, message, type: type);
}

bool _canUseFeature(
  BuildContext context,
  AppFeature feature, {
  bool listen = true,
}) {
  final entitlement = listen
      ? context.watch<EntitlementService>()
      : context.read<EntitlementService>();
  return entitlement.canUse(feature);
}

void _showPlusUnlockSheet(BuildContext context, AppFeature feature) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _PlusUnlockSheet(feature: feature),
  );
}

void _guardPlusFeature(
  BuildContext context,
  AppFeature feature,
  VoidCallback onAllowed,
) {
  if (_canUseFeature(context, feature, listen: false)) {
    onAllowed();
    return;
  }

  _showPlusUnlockSheet(context, feature);
}

Widget _plusBadge(BuildContext context, {bool compact = false}) {
  if (context.watch<EntitlementService>().isPlusUnlocked) {
    return const SizedBox.shrink();
  }

  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: compact ? 5 : 7,
      vertical: compact ? 2 : 3,
    ),
    decoration: BoxDecoration(
      color: CdbColors.accentPink.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: CdbColors.accentPink.withValues(alpha: 0.38)),
    ),
    child: Text(
      'PLUS',
      maxLines: 1,
      overflow: TextOverflow.clip,
      style: TextStyle(
        color: CdbColors.isDark(context)
            ? CdbColors.white
            : CdbColors.violetDark,
        fontSize: compact ? 8 : 9,
        fontWeight: FontWeight.w900,
        letterSpacing: 0,
      ),
    ),
  );
}

String _featureTitle(AppText text, AppFeature feature) {
  return switch (feature) {
    AppFeature.agenda => text.agenda,
    AppFeature.savings => text.savings,
    AppFeature.receivables => text.receivable,
    AppFeature.sales => text.sales,
    AppFeature.catalog => text.catalog,
    AppFeature.statements => text.statements,
    AppFeature.backup => text.backupAndTransfer,
  };
}

IconData _featureIcon(AppFeature feature) {
  return switch (feature) {
    AppFeature.agenda => Icons.calendar_today,
    AppFeature.savings => Icons.savings,
    AppFeature.receivables => Icons.trending_up,
    AppFeature.sales => Icons.point_of_sale,
    AppFeature.catalog => Icons.inventory_2_outlined,
    AppFeature.statements => Icons.description_outlined,
    AppFeature.backup => Icons.enhanced_encryption_outlined,
  };
}

class _PlusUnlockSheet extends StatelessWidget {
  final AppFeature feature;

  const _PlusUnlockSheet({required this.feature});

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final entitlement = context.watch<EntitlementService>();
    final benefits = [
      (AppFeature.agenda, text.plusBenefitAgenda),
      (AppFeature.savings, text.plusBenefitSavings),
      (AppFeature.receivables, text.plusBenefitReceivables),
      (AppFeature.sales, text.plusBenefitSales),
      (AppFeature.catalog, text.plusBenefitCatalog),
      (AppFeature.statements, text.plusBenefitStatements),
      (AppFeature.backup, text.plusBenefitBackup),
    ];

    return Padding(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      child: Material(
        color: CdbColors.panelOf(context),
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: _cdbSheetMaxHeight(context)),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: CdbColors.brandGradient,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          _featureIcon(feature),
                          color: CdbColors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    text.unlockPlus,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: CdbColors.textStrongOf(context),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 17,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _plusBadge(context),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              text.plusRequiredFor(
                                _featureTitle(text, feature),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: CdbColors.textMutedOf(context),
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: CdbColors.fieldOf(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: CdbColors.lineOf(context)),
                    ),
                    child: Text(
                      text.plusOneTimeDescription,
                      style: TextStyle(
                        color: CdbColors.textStrongOf(context),
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                  ),
                  if (entitlement.isPlusUnlocked) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: CdbColors.income.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: CdbColors.income.withValues(alpha: 0.34),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: CdbColors.income,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              text.plusUnlockedMessage,
                              style: TextStyle(
                                color: CdbColors.textStrongOf(context),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    text.plusIncludes,
                    style: TextStyle(
                      color: CdbColors.textStrongOf(context),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...benefits.map(
                    (benefit) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: CdbColors.brand.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _featureIcon(benefit.$1),
                              color: CdbColors.brand,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              benefit.$2,
                              style: TextStyle(
                                color: CdbColors.textStrongOf(context),
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (entitlement.lastError != null &&
                      !entitlement.isPlusUnlocked) ...[
                    Text(
                      entitlement.lastError!,
                      style: const TextStyle(
                        color: CdbColors.expense,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed:
                          entitlement.isLoading ||
                              entitlement.isPurchasing ||
                              entitlement.isPlusUnlocked ||
                              !entitlement.isStoreAvailable
                          ? null
                          : () async {
                              final started = await context
                                  .read<EntitlementService>()
                                  .purchasePlus();
                              if (!context.mounted) return;
                              final error = context
                                  .read<EntitlementService>()
                                  .lastError;
                              if (!started && error != null) {
                                _showCdbNotice(
                                  context,
                                  error,
                                  type: AppNoticeType.error,
                                );
                              }
                            },
                      icon: entitlement.isPurchasing || entitlement.isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: CdbColors.white,
                              ),
                            )
                          : const Icon(Icons.lock_open),
                      label: Text(
                        entitlement.isPlusUnlocked
                            ? text.plusUnlocked
                            : entitlement.isStoreAvailable
                            ? (entitlement.plusPrice == null
                                  ? text.buyPlus
                                  : text.buyPlusWithPrice(
                                      entitlement.plusPrice!,
                                    ))
                            : text.plusGooglePlayUnavailable,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed:
                          entitlement.isLoading ||
                              entitlement.isPurchasing ||
                              entitlement.isPlusUnlocked
                          ? null
                          : () async {
                              await context
                                  .read<EntitlementService>()
                                  .restorePurchases();
                              if (!context.mounted) return;
                              final service = context
                                  .read<EntitlementService>();
                              if (service.isPlusUnlocked) {
                                _showCdbNotice(
                                  context,
                                  text.plusUnlockedMessage,
                                  type: AppNoticeType.success,
                                );
                                Navigator.pop(context);
                              } else if (service.lastError != null) {
                                _showCdbNotice(
                                  context,
                                  service.lastError!,
                                  type: AppNoticeType.error,
                                );
                              }
                            },
                      icon: const Icon(Icons.restore),
                      label: Text(text.restorePurchase),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlusLockedPane extends StatelessWidget {
  final AppFeature feature;

  const _PlusLockedPane({required this.feature});

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final title = _featureTitle(text, feature);

    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: CdbColors.panelOf(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: CdbColors.lineOf(context)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: CdbColors.brandGradient,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                _featureIcon(feature),
                color: CdbColors.white,
                size: 26,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: CdbColors.textStrongOf(context),
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _plusBadge(context),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              text.plusRequiredFor(title),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: CdbColors.textMutedOf(context),
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: _ActionBtn(
                color: CdbColors.brand,
                icon: Icons.lock_open,
                label: text.unlockPlus,
                onTap: () => _showPlusUnlockSheet(context, feature),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlusLockedScaffold extends StatelessWidget {
  final AppFeature feature;

  const _PlusLockedScaffold({required this.feature});

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Scaffold(
      backgroundColor: CdbColors.pageOf(context),
      appBar: AppBar(
        backgroundColor: CdbColors.violetDark,
        elevation: 0,
        title: Text(_featureTitle(text, feature)),
      ),
      body: Padding(
        padding: EdgeInsets.all(_cdbPagePadding(context)),
        child: Center(child: _PlusLockedPane(feature: feature)),
      ),
    );
  }
}

Widget _cdbResponsiveActions({
  required List<Widget> children,
  double breakpoint = 380,
  double spacing = 10,
}) {
  return LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < breakpoint) {
        return Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              SizedBox(width: double.infinity, child: children[i]),
              if (i < children.length - 1) SizedBox(height: spacing),
            ],
          ],
        );
      }

      return Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            Expanded(child: children[i]),
            if (i < children.length - 1) SizedBox(width: spacing),
          ],
        ],
      );
    },
  );
}

enum _DashboardDateView { today, day, month }

enum _DashboardModuleShortcut { sales, catalog }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _quickGuideSeenKey = 'cdb_quick_guide_seen_v1';

  _DashboardDateView _dateView = _DashboardDateView.today;
  DateTime _selectedDay = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );
  DateTime _selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );
  bool _showQuickGuide = false;
  int _quickGuideStep = 0;
  final GlobalKey _guideProfileKey = GlobalKey(debugLabel: 'guide_profile');
  final GlobalKey _guideRegisterKey = GlobalKey(debugLabel: 'guide_register');
  final GlobalKey _guideSummaryKey = GlobalKey(debugLabel: 'guide_summary');
  final GlobalKey _guideSavingsKey = GlobalKey(debugLabel: 'guide_savings');
  final GlobalKey _guideAgendaKey = GlobalKey(debugLabel: 'guide_agenda');

  @override
  void initState() {
    super.initState();
    _loadQuickGuideState();
  }

  Future<void> _loadQuickGuideState() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenGuide = prefs.getBool(_quickGuideSeenKey) ?? false;
    if (!mounted || hasSeenGuide) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _showQuickGuide = true);
      _revealQuickGuideTarget(0);
    });
  }

  Future<void> _finishQuickGuide() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_quickGuideSeenKey, true);
    if (!mounted) return;
    setState(() => _showQuickGuide = false);
  }

  void _advanceQuickGuide(TabController tabController) {
    final next = _quickGuideStep + 1;
    if (next >= _QuickGuideOverlay.stepCount) {
      _finishQuickGuide();
      return;
    }

    setState(() => _quickGuideStep = next);

    if (next == 4) {
      tabController.animateTo(3);
    } else if (tabController.index == 3) {
      tabController.animateTo(0);
    }

    _revealQuickGuideTarget(next);
  }

  GlobalKey _quickGuideKeyForSlot(_GuideMarkerSlot slot) {
    return switch (slot) {
      _GuideMarkerSlot.profile => _guideProfileKey,
      _GuideMarkerSlot.register => _guideRegisterKey,
      _GuideMarkerSlot.summary => _guideSummaryKey,
      _GuideMarkerSlot.savings => _guideSavingsKey,
      _GuideMarkerSlot.agenda => _guideAgendaKey,
    };
  }

  void _revealQuickGuideTarget(int step) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !_showQuickGuide) return;
      final isEnglish = AppText.read(context).english;
      final data = _QuickGuideStepData.forStep(step, isEnglish);
      final targetContext = _quickGuideKeyForSlot(
        data.markerSlot,
      ).currentContext;
      if (targetContext == null) return;

      await Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        alignment: 0.34,
        alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
      );

      if (!mounted || !_showQuickGuide) return;
      setState(() {});
    });
  }

  void _openAddMovementSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddMovementSheet(),
    );
  }

  void _openSalesScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _SalesScreen(selectedMonth: _selectedMonth),
      ),
    );
  }

  void _openCatalogScreen(BuildContext context) {
    _guardPlusFeature(
      context,
      AppFeature.catalog,
      () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const _CatalogScreen()),
      ),
    );
  }

  Widget _modulesMenuButton(AppText text) {
    return PopupMenuButton<_DashboardModuleShortcut>(
      tooltip: text.moreModules,
      color: CdbColors.panelOf(context).withValues(alpha: 0.92),
      elevation: 14,
      shadowColor: CdbColors.brandIntense.withValues(alpha: 0.18),
      surfaceTintColor: CdbColors.panelTint.withValues(alpha: 0.20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: CdbColors.brand.withValues(alpha: 0.14)),
      ),
      onSelected: (value) {
        switch (value) {
          case _DashboardModuleShortcut.sales:
            _openSalesScreen(context);
            break;
          case _DashboardModuleShortcut.catalog:
            _openCatalogScreen(context);
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _DashboardModuleShortcut.sales,
          padding: const EdgeInsets.all(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              gradient: CdbColors.isDark(context)
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        CdbColors.darkField.withValues(alpha: 0.92),
                        CdbColors.darkPanelSoft.withValues(alpha: 0.92),
                      ],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        CdbColors.white.withValues(alpha: 0.92),
                        CdbColors.field.withValues(alpha: 0.72),
                      ],
                    ),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: CdbColors.brand.withValues(alpha: 0.10),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.point_of_sale, color: CdbColors.brand),
                const SizedBox(width: 10),
                Text(
                  text.sales,
                  style: TextStyle(
                    color: CdbColors.textStrongOf(context),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
        PopupMenuItem(
          value: _DashboardModuleShortcut.catalog,
          padding: const EdgeInsets.all(8),
          child: _ModuleMenuItem(
            icon: Icons.inventory_2_outlined,
            label: text.catalog,
            isPlus: !_canUseFeature(context, AppFeature.catalog, listen: false),
          ),
        ),
      ],
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: CdbColors.panelOf(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: CdbColors.lineOf(context)),
        ),
        child: Icon(
          Icons.menu_rounded,
          color: CdbColors.brandIntense,
          size: 22,
        ),
      ),
    );
  }

  void _selectAgendaFinancialDay(DateTime day) {
    setState(() {
      _dateView = _DashboardDateView.day;
      _selectedDay = DateTime(day.year, day.month, day.day);
      _selectedMonth = DateTime(day.year, day.month, 1);
    });
  }

  Widget _buildHeader(BuildContext context) {
    final text = AppText.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: CdbColors.brandGradient,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: CdbColors.white.withValues(alpha: 0.14)),
            boxShadow: [
              BoxShadow(
                color: CdbColors.brandIntense.withValues(alpha: 0.18),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: _compactHeaderMeta(context, text),
        );
      },
    );
  }

  Widget _compactHeaderMeta(BuildContext context, AppText text) {
    return Row(
      children: [
        Flexible(
          fit: FlexFit.tight,
          child: Align(
            alignment: Alignment.centerLeft,
            child: KeyedSubtree(
              key: _guideProfileKey,
              child: _profileChip(context),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          fit: FlexFit.loose,
          child: Align(
            alignment: Alignment.centerRight,
            child: _periodChip(text),
          ),
        ),
      ],
    );
  }

  String _monthLabel(DateTime d) {
    final months = AppText.of(context).english
        ? const [
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
          ]
        : const [
            'Ene',
            'Feb',
            'Mar',
            'Abr',
            'May',
            'Jun',
            'Jul',
            'Ago',
            'Sep',
            'Oct',
            'Nov',
            'Dic',
          ];
    return '${months[d.month - 1]} ${d.year}';
  }

  String _dayLabel(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  DateTime get _activeDay {
    final now = DateTime.now();
    if (_dateView == _DashboardDateView.today) {
      return DateTime(now.year, now.month, now.day);
    }
    return DateTime(_selectedDay.year, _selectedDay.month, _selectedDay.day);
  }

  String _activePeriodLabel(AppText text) {
    if (_dateView == _DashboardDateView.month) {
      return _monthLabel(_selectedMonth);
    }
    return _dateView == _DashboardDateView.today
        ? text.today
        : _dayLabel(_selectedDay);
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: _selectedDay,
    );

    if (picked == null) return;
    setState(() {
      _dateView = _DashboardDateView.day;
      _selectedDay = DateTime(picked.year, picked.month, picked.day);
      _selectedMonth = DateTime(picked.year, picked.month, 1);
    });
  }

  Future<void> _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: _selectedMonth,
      initialDatePickerMode: DatePickerMode.year,
    );

    if (picked == null) return;
    setState(() {
      _dateView = _DashboardDateView.month;
      _selectedMonth = DateTime(picked.year, picked.month, 1);
    });
  }

  Future<void> _showPeriodSelector(AppText text) async {
    final selected = await showModalBottomSheet<_DashboardDateView>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Material(
              color: CdbColors.panelOf(context),
              borderRadius: BorderRadius.circular(22),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _periodOptionTile(
                      context: context,
                      icon: Icons.today,
                      label: text.viewToday,
                      selected: _dateView == _DashboardDateView.today,
                      value: _DashboardDateView.today,
                    ),
                    _periodOptionTile(
                      context: context,
                      icon: Icons.edit_calendar,
                      label: text.viewDay,
                      selected: _dateView == _DashboardDateView.day,
                      value: _DashboardDateView.day,
                    ),
                    _periodOptionTile(
                      context: context,
                      icon: Icons.calendar_month,
                      label: text.viewMonth,
                      selected: _dateView == _DashboardDateView.month,
                      value: _DashboardDateView.month,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (selected == null) return;
    if (!mounted) return;

    if (selected == _DashboardDateView.today) {
      final now = DateTime.now();
      setState(() {
        _dateView = _DashboardDateView.today;
        _selectedDay = DateTime(now.year, now.month, now.day);
        _selectedMonth = DateTime(now.year, now.month, 1);
      });
      return;
    }

    if (selected == _DashboardDateView.day) {
      await _pickDay();
      return;
    }

    await _pickMonth();
  }

  Widget _periodOptionTile({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool selected,
    required _DashboardDateView value,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: selected ? CdbColors.brand : CdbColors.textMutedOf(context),
      ),
      title: Text(
        label,
        style: TextStyle(
          color: selected ? CdbColors.brand : CdbColors.textStrongOf(context),
          fontWeight: FontWeight.w900,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_circle, color: CdbColors.brand)
          : null,
      onTap: () => Navigator.pop(context, value),
    );
  }

  Widget _periodChip(AppText text) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => _showPeriodSelector(text),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_month,
              size: 16,
              color: CdbColors.white.withValues(alpha: 0.92),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                _activePeriodLabel(text),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: CdbColors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12.5,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more, size: 16, color: CdbColors.white),
          ],
        ),
      ),
    );
  }

  Widget _profileChip(BuildContext context) {
    final profile = context.watch<AppStore>().profile;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const _EditProfileSheet(),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    profile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: CdbColors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    '${profile.language} · ${profile.currencyCode}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: CdbColors.white.withValues(alpha: 0.76),
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.expand_more, size: 18, color: CdbColors.white),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 430;
    final pagePadding = _cdbPagePadding(context);
    final panelPadding = _cdbPanelPadding(context);
    final panelRadius = isCompact ? 20.0 : 28.0;
    return Container(
      decoration: BoxDecoration(
        gradient: CdbColors.appBackgroundGradientOf(context),
      ),
      child: DefaultTabController(
        length: 4,
        child: Builder(
          builder: (context) {
            final tabController = DefaultTabController.of(context);

            return Scaffold(
              backgroundColor: Colors.transparent,
              floatingActionButton: AnimatedBuilder(
                animation: tabController,
                builder: (context, _) {
                  if (tabController.index == 3) {
                    return const SizedBox.shrink();
                  }

                  return Material(
                    key: _guideRegisterKey,
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => _openAddMovementSheet(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: CdbColors.brand,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: CdbColors.brand.withValues(alpha: 0.20),
                              blurRadius: 18,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.add, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              text.register,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.endFloat,
              body: Stack(
                children: [
                  SafeArea(
                    child: Padding(
                      padding: EdgeInsets.all(pagePadding),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: CdbColors.panelGradientOf(context),
                          borderRadius: BorderRadius.circular(panelRadius),
                          border: Border.all(color: CdbColors.lineOf(context)),
                          boxShadow: [
                            BoxShadow(
                              color: CdbColors.black.withValues(alpha: 0.08),
                              blurRadius: isCompact ? 18 : 34,
                              offset: Offset(0, isCompact ? 8 : 18),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(panelRadius),
                          child: Padding(
                            padding: EdgeInsets.all(panelPadding),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildHeader(context),
                                const SizedBox(height: 18),
                                Container(
                                  padding: EdgeInsets.all(isCompact ? 4 : 6),
                                  decoration: BoxDecoration(
                                    color: CdbColors.fieldOf(context),
                                    borderRadius: BorderRadius.circular(
                                      isCompact ? 14 : 16,
                                    ),
                                    border: Border.all(
                                      color: CdbColors.lineOf(context),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      _modulesMenuButton(text),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: TabBar(
                                          indicator: BoxDecoration(
                                            color: CdbColors.violetDark,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: CdbColors.brand
                                                    .withValues(alpha: 0.16),
                                                blurRadius: 10,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          indicatorSize:
                                              TabBarIndicatorSize.tab,
                                          labelColor: CdbColors.white,
                                          unselectedLabelColor:
                                              CdbColors.brandIntense,
                                          labelStyle: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 13,
                                          ),
                                          unselectedLabelStyle: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                          dividerColor: Colors.transparent,
                                          tabs: [
                                            Tab(
                                              child: Text(
                                                text.summary,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Tab(
                                              child: Text(
                                                text.income,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Tab(
                                              child: Text(
                                                text.expenses,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Tab(
                                              child: KeyedSubtree(
                                                key: _guideAgendaKey,
                                                child: Text(
                                                  text.agenda,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Expanded(
                                  child: TabBarView(
                                    children: [
                                      _ResumenTab(
                                        selectedMonth: _selectedMonth,
                                        summaryKey: _guideSummaryKey,
                                        savingsKey: _guideSavingsKey,
                                      ),
                                      _IngresosTab(
                                        dateView: _dateView,
                                        selectedDay: _activeDay,
                                        selectedMonth: _selectedMonth,
                                      ),
                                      _GastosTab(
                                        dateView: _dateView,
                                        selectedDay: _activeDay,
                                        selectedMonth: _selectedMonth,
                                      ),
                                      _AgendaTab(
                                        onFinancialDaySelected:
                                            _selectAgendaFinancialDay,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_showQuickGuide)
                    _QuickGuideOverlay(
                      step: _quickGuideStep,
                      targetKeys: {
                        _GuideMarkerSlot.profile: _guideProfileKey,
                        _GuideMarkerSlot.register: _guideRegisterKey,
                        _GuideMarkerSlot.summary: _guideSummaryKey,
                        _GuideMarkerSlot.savings: _guideSavingsKey,
                        _GuideMarkerSlot.agenda: _guideAgendaKey,
                      },
                      onSkip: _finishQuickGuide,
                      onNext: () => _advanceQuickGuide(tabController),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _QuickGuideOverlay extends StatefulWidget {
  static const stepCount = 5;

  final int step;
  final Map<_GuideMarkerSlot, GlobalKey> targetKeys;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  const _QuickGuideOverlay({
    required this.step,
    required this.targetKeys,
    required this.onSkip,
    required this.onNext,
  });

  @override
  State<_QuickGuideOverlay> createState() => _QuickGuideOverlayState();
}

class _QuickGuideOverlayState extends State<_QuickGuideOverlay> {
  int _trackingFrames = 0;

  @override
  void initState() {
    super.initState();
    _trackTargetMotion();
  }

  @override
  void didUpdateWidget(covariant _QuickGuideOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step != widget.step) {
      _trackTargetMotion();
    }
  }

  void _trackTargetMotion() {
    _trackingFrames = 24;
    WidgetsBinding.instance.addPostFrameCallback(_refreshWhileTargetMoves);
  }

  void _refreshWhileTargetMoves(Duration _) {
    if (!mounted || _trackingFrames <= 0) return;
    _trackingFrames -= 1;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback(_refreshWhileTargetMoves);
  }

  @override
  Widget build(BuildContext context) {
    final isEnglish = AppText.of(context).english;
    final data = _QuickGuideStepData.forStep(widget.step, isEnglish);
    final size = MediaQuery.sizeOf(context);
    final isCompact = size.width < 430;
    final bubbleWidth = isCompact ? size.width - 32 : 360.0;
    final marker = _targetRect(context, size, data.markerSlot, isCompact);
    final bubbleLeft = _bubbleLeft(size.width, bubbleWidth, data.alignment);
    final bubbleTop = _bubbleTop(
      size.height,
      marker,
      data.placement,
      isCompact,
    );
    final isLast = widget.step == _QuickGuideOverlay.stepCount - 1;

    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(color: CdbColors.black.withValues(alpha: 0.14)),
            ),
            _GuideTargetHalo(rect: marker),
            Positioned(
              left: bubbleLeft,
              top: bubbleTop,
              width: bubbleWidth,
              child: _QuickGuideBubble(
                icon: data.icon,
                title: data.title,
                message: data.message,
                step: widget.step,
                totalSteps: _QuickGuideOverlay.stepCount,
                nextLabel: isLast
                    ? (isEnglish ? 'Done' : 'Listo')
                    : (isEnglish ? 'Next' : 'Siguiente'),
                skipLabel: isEnglish ? 'Skip' : 'Saltar',
                onNext: widget.onNext,
                onSkip: widget.onSkip,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Rect _targetRect(
    BuildContext context,
    Size size,
    _GuideMarkerSlot slot,
    bool isCompact,
  ) {
    final fallback = _fallbackMarkerRect(size, slot, isCompact);
    final targetContext = widget.targetKeys[slot]?.currentContext;
    final targetBox = targetContext?.findRenderObject();
    final overlayBox = context.findRenderObject();

    if (targetBox is! RenderBox ||
        overlayBox is! RenderBox ||
        !targetBox.hasSize ||
        !overlayBox.hasSize) {
      return fallback;
    }

    final topLeft = overlayBox.globalToLocal(
      targetBox.localToGlobal(Offset.zero),
    );
    final targetSize = targetBox.size;
    final horizontalPadding = switch (slot) {
      _GuideMarkerSlot.register => 10.0,
      _GuideMarkerSlot.agenda => 8.0,
      _ => 12.0,
    };
    final verticalPadding = switch (slot) {
      _GuideMarkerSlot.register => 8.0,
      _GuideMarkerSlot.agenda => 10.0,
      _ => 12.0,
    };
    final minWidth = switch (slot) {
      _GuideMarkerSlot.agenda => 72.0,
      _GuideMarkerSlot.profile => 128.0,
      _ => 96.0,
    };
    final minHeight = switch (slot) {
      _GuideMarkerSlot.agenda => 46.0,
      _ => 58.0,
    };

    final targetRect = Rect.fromCenter(
      center: topLeft + Offset(targetSize.width / 2, targetSize.height / 2),
      width: targetSize.width < minWidth ? minWidth : targetSize.width,
      height: targetSize.height < minHeight ? minHeight : targetSize.height,
    );
    final highlighted = Rect.fromLTRB(
      targetRect.left - horizontalPadding,
      targetRect.top - verticalPadding,
      targetRect.right + horizontalPadding,
      targetRect.bottom + verticalPadding,
    );

    return _clampRect(highlighted, size);
  }

  Rect _clampRect(Rect rect, Size size) {
    const edge = 12.0;
    final maxWidth = (size.width - edge * 2).clamp(1.0, double.infinity);
    final maxHeight = (size.height - edge * 2).clamp(1.0, double.infinity);
    final width = rect.width.clamp(1.0, maxWidth);
    final height = rect.height.clamp(1.0, maxHeight);
    final left = rect.left.clamp(edge, size.width - width - edge);
    final top = rect.top.clamp(edge, size.height - height - edge);
    return Rect.fromLTWH(left, top, width, height);
  }
}

class _GuideTargetHalo extends StatelessWidget {
  final Rect rect;

  const _GuideTargetHalo({required this.rect});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(rect.height < 64 ? 18 : 22);

    return Stack(
      children: [
        Positioned.fromRect(
          rect: rect,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: CdbColors.accentPink.withValues(alpha: 0.08),
                borderRadius: radius,
                border: Border.all(
                  color: CdbColors.accentPink.withValues(alpha: 0.72),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: CdbColors.accentPink.withValues(alpha: 0.22),
                    blurRadius: 42,
                    spreadRadius: 12,
                  ),
                  BoxShadow(
                    color: CdbColors.white.withValues(alpha: 0.14),
                    blurRadius: 18,
                    spreadRadius: -5,
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned.fromRect(
          rect: rect.deflate(7),
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: CdbColors.white.withValues(alpha: 0.08),
                borderRadius: radius,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

double _bubbleLeft(double width, double bubbleWidth, _GuideAlignment align) {
  const margin = 16.0;
  return switch (align) {
    _GuideAlignment.left => margin,
    _GuideAlignment.right => width - bubbleWidth - margin,
    _GuideAlignment.center => (width - bubbleWidth) / 2,
  };
}

double _bubbleTop(
  double height,
  Rect marker,
  _GuideBubblePlacement placement,
  bool isCompact,
) {
  final bubbleHeight = isCompact ? 178.0 : 166.0;
  const margin = 16.0;
  const gap = 14.0;

  double placeAbove() => marker.top - bubbleHeight - gap;
  double placeBelow() => marker.bottom + gap;

  final preferred = switch (placement) {
    _GuideBubblePlacement.above => placeAbove(),
    _GuideBubblePlacement.below => placeBelow(),
  };

  final fallback = switch (placement) {
    _GuideBubblePlacement.above => placeBelow(),
    _GuideBubblePlacement.below => placeAbove(),
  };

  final top = preferred >= margin && preferred + bubbleHeight <= height - margin
      ? preferred
      : fallback;
  return top.clamp(margin, height - bubbleHeight - margin);
}

Rect _fallbackMarkerRect(Size size, _GuideMarkerSlot slot, bool isCompact) {
  final width = size.width;
  final height = size.height;
  return switch (slot) {
    _GuideMarkerSlot.profile => Rect.fromLTWH(
      18,
      isCompact ? 44 : 48,
      isCompact ? width * 0.50 : width * 0.40,
      54,
    ),
    _GuideMarkerSlot.register => Rect.fromLTWH(
      width - (isCompact ? 150 : 164),
      height - 98,
      isCompact ? 130 : 144,
      56,
    ),
    _GuideMarkerSlot.summary => Rect.fromLTWH(
      32,
      isCompact ? 220 : 232,
      width - 64,
      isCompact ? 94 : 104,
    ),
    _GuideMarkerSlot.savings => Rect.fromLTWH(
      36,
      isCompact ? 322 : 344,
      width - 72,
      isCompact ? 82 : 92,
    ),
    _GuideMarkerSlot.agenda => Rect.fromLTWH(
      width * 0.735,
      isCompact ? 150 : 162,
      width * 0.20,
      46,
    ),
  };
}

class _QuickGuideBubble extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final int step;
  final int totalSteps;
  final String nextLabel;
  final String skipLabel;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const _QuickGuideBubble({
    required this.icon,
    required this.title,
    required this.message,
    required this.step,
    required this.totalSteps,
    required this.nextLabel,
    required this.skipLabel,
    required this.onNext,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = CdbColors.isDark(context);
    final background = isDark
        ? CdbColors.darkPanel.withValues(alpha: 0.94)
        : CdbColors.white.withValues(alpha: 0.94);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CdbColors.accentPink.withValues(alpha: 0.32)),
        boxShadow: [
          BoxShadow(
            color: CdbColors.black.withValues(alpha: isDark ? 0.38 : 0.18),
            blurRadius: 32,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: CdbColors.brandGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: CdbColors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: CdbColors.textStrongOf(context),
                      fontWeight: FontWeight.w900,
                      fontSize: 15.5,
                    ),
                  ),
                ),
                Text(
                  '${step + 1}/$totalSteps',
                  style: TextStyle(
                    color: CdbColors.textMutedOf(context),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              message,
              style: TextStyle(
                color: CdbColors.textMutedOf(context),
                fontWeight: FontWeight.w700,
                height: 1.28,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton(onPressed: onSkip, child: Text(skipLabel)),
                const Spacer(),
                FilledButton.icon(
                  onPressed: onNext,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: Text(nextLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _GuideAlignment { left, center, right }

enum _GuideBubblePlacement { above, below }

enum _GuideMarkerSlot { profile, register, summary, savings, agenda }

class _QuickGuideStepData {
  final IconData icon;
  final String title;
  final String message;
  final _GuideAlignment alignment;
  final _GuideBubblePlacement placement;
  final _GuideMarkerSlot markerSlot;

  const _QuickGuideStepData({
    required this.icon,
    required this.title,
    required this.message,
    required this.alignment,
    required this.placement,
    required this.markerSlot,
  });

  static _QuickGuideStepData forStep(int step, bool isEnglish) {
    return switch (step) {
      0 => _QuickGuideStepData(
        icon: Icons.person,
        title: isEnglish ? 'Your profile' : 'Tu perfil',
        message: isEnglish
            ? 'Here you keep your name, language, appearance and currency ready for the whole app.'
            : 'Aqui dejas listo tu nombre, idioma, apariencia y moneda para toda la app.',
        alignment: _GuideAlignment.left,
        placement: _GuideBubblePlacement.below,
        markerSlot: _GuideMarkerSlot.profile,
      ),
      1 => _QuickGuideStepData(
        icon: Icons.add_circle,
        title: isEnglish ? 'Register money movements' : 'Registra movimientos',
        message: isEnglish
            ? 'Register income, expenses and receivable accounts from here. Sales live in the modules menu.'
            : 'Registra ingresos, gastos y cuentas por cobrar desde aqui. Ventas vive en el menu de modulos.',
        alignment: _GuideAlignment.right,
        placement: _GuideBubblePlacement.above,
        markerSlot: _GuideMarkerSlot.register,
      ),
      2 => _QuickGuideStepData(
        icon: Icons.receipt_long,
        title: isEnglish ? 'Statements and summary' : 'Resumen y estados',
        message: isEnglish
            ? 'The summary gathers pending balances, profit and statement tools so you can review the month quickly.'
            : 'El resumen reune saldos pendientes, utilidad y estados de cuenta para revisar el mes rapido.',
        alignment: _GuideAlignment.center,
        placement: _GuideBubblePlacement.below,
        markerSlot: _GuideMarkerSlot.summary,
      ),
      3 => _QuickGuideStepData(
        icon: Icons.savings,
        title: isEnglish ? 'Savings goals' : 'Metas de ahorro',
        message: isEnglish
            ? 'From savings you can create goals, add contributions and follow progress without mixing it with expenses.'
            : 'Desde ahorros puedes crear metas, registrar aportaciones y seguir el avance sin mezclarlo con gastos.',
        alignment: _GuideAlignment.center,
        placement: _GuideBubblePlacement.above,
        markerSlot: _GuideMarkerSlot.savings,
      ),
      _ => _QuickGuideStepData(
        icon: Icons.calendar_today,
        title: isEnglish ? 'Agenda and shortcuts' : 'Agenda y atajos',
        message: isEnglish
            ? 'Agenda organizes dates, notes, tasks and quick financial shortcuts for the selected day.'
            : 'Agenda organiza fechas, notas, tareas y atajos financieros para el dia seleccionado.',
        alignment: _GuideAlignment.right,
        placement: _GuideBubblePlacement.below,
        markerSlot: _GuideMarkerSlot.agenda,
      ),
    };
  }
}

class _ResumenTab extends StatelessWidget {
  final DateTime selectedMonth;
  final GlobalKey summaryKey;
  final GlobalKey savingsKey;

  const _ResumenTab({
    required this.selectedMonth,
    required this.summaryKey,
    required this.savingsKey,
  });

  static final Uri _websiteUri = Uri.parse('https://eslaclave-web.web.app/');

  Future<void> _openWebsite(BuildContext context) async {
    final text = AppText.read(context);
    final opened = await launchUrl(
      _websiteUri,
      mode: LaunchMode.externalApplication,
    );

    if (!context.mounted) return;
    if (!opened) {
      _showCdbNotice(
        context,
        text.english
            ? 'Could not open the website.'
            : 'No se pudo abrir la pagina web.',
        type: AppNoticeType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final text = AppText.of(context);
    final monthlyProfit = store.estimatedProfitForMonth(selectedMonth);
    final historicalProfit = store.estimatedProfit;
    final canUseReceivables = _canUseFeature(context, AppFeature.receivables);
    final canUseSavings = _canUseFeature(context, AppFeature.savings);
    return ListView(
      children: [
        KeyedSubtree(
          key: summaryKey,
          child: ResumenActionCard(
            titulo: text.receivable,
            subtitle: text.pendingToReceive,
            monto: canUseReceivables
                ? cdbFormatMoney(store.totalReceivablePending)
                : '',
            color: CdbColors.income,
            icon: Icons.trending_up,
            isPlus: true,
            onTap: () {
              _guardPlusFeature(
                context,
                AppFeature.receivables,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MovementsDetailScreen(
                      type: MovementDetailType.porCobrar,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        ResumenActionCard(
          titulo: text.payable,
          subtitle: text.pendingToPay,
          monto: cdbFormatMoney(store.totalPayablePending),
          color: CdbColors.expense,
          icon: Icons.trending_down,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MovementsDetailScreen(
                  type: MovementDetailType.porPagar,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        KeyedSubtree(
          key: savingsKey,
          child: ResumenActionCard(
            titulo: text.savings,
            subtitle: text.goalsAndProgress,
            monto: canUseSavings ? cdbFormatMoney(store.totalSaved) : '',
            color: CdbColors.savings,
            icon: Icons.savings,
            isPlus: true,
            onTap: () {
              _guardPlusFeature(
                context,
                AppFeature.savings,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SavingsPlansScreen()),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ProfitMetricCard(
                title: text.estimatedProfit,
                subtitle: text.monthlyTotal,
                amount: cdbFormatMoney(monthlyProfit),
                color: CdbColors.settled,
                icon: Icons.calendar_month,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ProfitMetricCard(
                title: text.historicalProfit,
                subtitle: text.incomeMinusExpenses,
                amount: cdbFormatMoney(historicalProfit),
                color: CdbColors.brand,
                icon: Icons.history,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ResumenActionCard(
          titulo: text.statements,
          subtitle: text.exportPdfExcel,
          monto: '',
          color: CdbColors.brand,
          icon: Icons.description_outlined,
          isPlus: true,
          onTap: () {
            _guardPlusFeature(
              context,
              AppFeature.statements,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AccountStatementScreen(),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        ResumenActionCard(
          titulo: text.news,
          subtitle: 'eslaclave-web.web.app',
          monto: '',
          color: CdbColors.accentPink,
          icon: Icons.public,
          onTap: () => _openWebsite(context),
        ),
      ],
    );
  }
}

class ResumenActionCard extends StatelessWidget {
  final String titulo;
  final String subtitle;
  final String monto;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final bool isPlus;

  const ResumenActionCard({
    super.key,
    required this.titulo,
    required this.subtitle,
    required this.monto,
    required this.icon,
    required this.color,
    this.onTap,
    this.isPlus = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    final iconBg = color.withValues(alpha: 0.10);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: CdbColors.panelOf(context),
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          mouseCursor: onTap != null
              ? SystemMouseCursors.click
              : MouseCursor.defer,
          child: Ink(
            decoration: BoxDecoration(
              color: CdbColors.panelOf(context),
              borderRadius: radius,
              border: Border.all(color: color.withValues(alpha: 0.14)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.045),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                titulo,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: CdbColors.textStrongOf(context),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            if (isPlus) ...[
                              const SizedBox(width: 8),
                              _plusBadge(context),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: CdbColors.textMutedOf(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    monto,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfitMetricCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String amount;
  final IconData icon;
  final Color color;

  const _ProfitMetricCard({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 112),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: color.withValues(alpha: 0.55), width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: CdbColors.textStrongOf(context),
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    height: 1.05,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: CdbColors.textMutedOf(context),
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyTrendChart extends StatelessWidget {
  final String title;
  final DateTime anchorMonth;
  final Color color;
  final double Function(DateTime month) valueForMonth;
  final String Function(DateTime month) monthLabel;

  const _MonthlyTrendChart({
    required this.title,
    required this.anchorMonth,
    required this.color,
    required this.valueForMonth,
    required this.monthLabel,
  });

  @override
  Widget build(BuildContext context) {
    final months = List.generate(
      4,
      (index) => DateTime(anchorMonth.year, anchorMonth.month - (3 - index), 1),
    );
    final values = months.map(valueForMonth).toList();
    final maxValue = values.fold<double>(
      0,
      (current, value) => value > current ? value : current,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CdbColors.panelOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.stacked_bar_chart, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: CdbColors.textStrongOf(context),
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 152,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < months.length; i++) ...[
                  Expanded(
                    child: _TrendBar(
                      label: monthLabel(months[i]),
                      value: values[i],
                      maxValue: maxValue,
                      color: color,
                    ),
                  ),
                  if (i < months.length - 1) const SizedBox(width: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendBar extends StatelessWidget {
  final String label;
  final double value;
  final double maxValue;
  final Color color;

  const _TrendBar({
    required this.label,
    required this.value,
    required this.maxValue,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = maxValue <= 0 ? 0.0 : (value / maxValue).clamp(0.0, 1.0);
    final barHeight = 18.0 + (82.0 * ratio);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          cdbFormatMoney(value),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: value <= 0 ? CdbColors.textMutedOf(context) : color,
            fontSize: 10,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: double.infinity,
          height: barHeight,
          constraints: const BoxConstraints(maxWidth: 44),
          decoration: BoxDecoration(
            color: value <= 0
                ? CdbColors.lineOf(context)
                : color.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: CdbColors.textMutedOf(context),
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _IngresosTab extends StatelessWidget {
  final _DashboardDateView dateView;
  final DateTime selectedDay;
  final DateTime selectedMonth;
  const _IngresosTab({
    required this.dateView,
    required this.selectedDay,
    required this.selectedMonth,
  });

  Widget _sectionTitle(String text, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  String _monthLabel(DateTime d, AppText text) {
    final months = text.english
        ? const [
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
          ]
        : const [
            'Ene',
            'Feb',
            'Mar',
            'Abr',
            'May',
            'Jun',
            'Jul',
            'Ago',
            'Sep',
            'Oct',
            'Nov',
            'Dic',
          ];
    return months[d.month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = context.watch<AppStore>();
    final text = AppText.of(context);

    if (dateView == _DashboardDateView.month) {
      final monthIncome = store.totalIncomeForMonth(selectedMonth);

      return ListView(
        children: [
          _sectionTitle(text.selectedMonth, theme),
          const SizedBox(height: 12),
          LineItem(
            label: text.totalIncome,
            subtitle: text.monthlyTotal,
            value: cdbFormatMoney(monthIncome),
            valueColor: CdbColors.income,
            icon: Icons.bar_chart,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MonthlyIncomeScreen(month: selectedMonth),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          _MonthlyTrendChart(
            title: text.english ? 'Income trend' : 'Ingresos por mes',
            anchorMonth: selectedMonth,
            color: CdbColors.income,
            valueForMonth: store.totalIncomeForMonth,
            monthLabel: (month) => _monthLabel(month, text),
          ),
        ],
      );
    }

    final dayItems = store.incomeItemsForDay(selectedDay);
    final sectionTitle = dateView == _DashboardDateView.today
        ? text.today
        : '${text.selectedDay}: ${_fmtDate(selectedDay)}';

    final dayIncome = dayItems
        .where(
          (e) =>
              e.type == MovementType.saleCash ||
              e.type == MovementType.incomeDaily,
        )
        .fold<double>(0, (sum, e) => sum + e.amount);

    final otherIncome = dayItems
        .where(
          (e) =>
              e.type == MovementType.incomeOther ||
              e.type == MovementType.debtPaymentReceived,
        )
        .fold<double>(0, (sum, e) => sum + e.amount);

    final monthIncome = store.totalIncomeForMonth(selectedMonth);

    return ListView(
      children: [
        _sectionTitle(sectionTitle, theme),
        const SizedBox(height: 12),

        LineItem(
          label: text.income,
          subtitle: text.dailyIncome,
          value: cdbFormatMoney(dayIncome),
          valueColor: CdbColors.income,
          icon: Icons.point_of_sale,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => IncomeDetailScreen(
                  type: IncomeDetailType.ingresosDia,
                  day: selectedDay,
                ),
              ),
            );
          },
        ),

        LineItem(
          label: text.otherIncome,
          subtitle: text.dailyIncome,
          value: cdbFormatMoney(otherIncome),
          valueColor: CdbColors.income,
          icon: Icons.attach_money,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => IncomeDetailScreen(
                  type: IncomeDetailType.otrosIngresos,
                  day: selectedDay,
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 20),
        _sectionTitle(text.selectedMonth, theme),
        const SizedBox(height: 12),

        LineItem(
          label: text.totalIncome,
          subtitle: text.monthlyTotal,
          value: cdbFormatMoney(monthIncome),
          valueColor: CdbColors.income,
          icon: Icons.bar_chart,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MonthlyIncomeScreen(month: selectedMonth),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        _MonthlyTrendChart(
          title: text.english ? 'Income trend' : 'Ingresos por mes',
          anchorMonth: selectedMonth,
          color: CdbColors.income,
          valueForMonth: store.totalIncomeForMonth,
          monthLabel: (month) => _monthLabel(month, text),
        ),
      ],
    );
  }
}

class _GastosTab extends StatelessWidget {
  final _DashboardDateView dateView;
  final DateTime selectedDay;
  final DateTime selectedMonth;
  const _GastosTab({
    required this.dateView,
    required this.selectedDay,
    required this.selectedMonth,
  });

  Widget _sectionTitle(String text, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  String _monthLabel(DateTime d, AppText text) {
    final months = text.english
        ? const [
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
          ]
        : const [
            'Ene',
            'Feb',
            'Mar',
            'Abr',
            'May',
            'Jun',
            'Jul',
            'Ago',
            'Sep',
            'Oct',
            'Nov',
            'Dic',
          ];
    return months[d.month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = context.watch<AppStore>();
    final text = AppText.of(context);

    if (dateView == _DashboardDateView.month) {
      final monthExpense = store.totalExpenseForMonth(selectedMonth);

      return ListView(
        children: [
          _sectionTitle(text.selectedMonth, theme),
          const SizedBox(height: 12),
          LineItem(
            label: text.totalExpenses,
            subtitle: text.monthlyTotal,
            value: cdbFormatMoney(monthExpense),
            valueColor: CdbColors.expense,
            icon: Icons.bar_chart,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MonthlyExpenseScreen(month: selectedMonth),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          _MonthlyTrendChart(
            title: text.english ? 'Expense trend' : 'Gastos por mes',
            anchorMonth: selectedMonth,
            color: CdbColors.expense,
            valueForMonth: store.totalExpenseForMonth,
            monthLabel: (month) => _monthLabel(month, text),
          ),
        ],
      );
    }

    final dayItems = store.expenseItemsForDay(selectedDay);
    final sectionTitle = dateView == _DashboardDateView.today
        ? text.today
        : '${text.selectedDay}: ${_fmtDate(selectedDay)}';

    final cashExpense = dayItems
        .where((e) => e.type == MovementType.expenseCash)
        .fold<double>(0, (sum, e) => sum + e.amount);

    final creditExpense = dayItems
        .where((e) => e.type == MovementType.expenseCredit)
        .fold<double>(0, (sum, e) => sum + e.amount);

    final monthExpense = store.totalExpenseForMonth(selectedMonth);

    return ListView(
      children: [
        _sectionTitle(sectionTitle, theme),
        const SizedBox(height: 12),

        LineItem(
          label: text.cashExpense,
          subtitle: dateView == _DashboardDateView.today
              ? text.paidToday
              : text.selectedDay,
          value: cdbFormatMoney(cashExpense),
          valueColor: CdbColors.expense,
          icon: Icons.payments,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ExpenseDetailScreen(
                  type: ExpenseDetailType.gastoContado,
                  day: selectedDay,
                ),
              ),
            );
          },
        ),

        LineItem(
          label: text.creditExpense,
          subtitle: text.financedPurchases,
          value: cdbFormatMoney(creditExpense),
          valueColor: CdbColors.expense,
          icon: Icons.credit_card,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ExpenseDetailScreen(
                  type: ExpenseDetailType.gastoCredito,
                  day: selectedDay,
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 20),
        _sectionTitle(text.selectedMonth, theme),
        const SizedBox(height: 12),

        LineItem(
          label: text.totalExpenses,
          subtitle: text.monthlyTotal,
          value: cdbFormatMoney(monthExpense),
          valueColor: CdbColors.expense,
          icon: Icons.bar_chart,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MonthlyExpenseScreen(month: selectedMonth),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        _MonthlyTrendChart(
          title: text.english ? 'Expense trend' : 'Gastos por mes',
          anchorMonth: selectedMonth,
          color: CdbColors.expense,
          valueForMonth: store.totalExpenseForMonth,
          monthLabel: (month) => _monthLabel(month, text),
        ),
      ],
    );
  }
}
