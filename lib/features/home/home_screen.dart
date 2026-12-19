import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/pregnancy_data.dart';
import '../../core/models/models.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';
import '../../core/widgets/motion_widgets.dart';

/// Dawn Chapter 风格首页（Today）
/// 暖米色纸底 + 晨光晕 + 发光孕周章节封面 + 精细刻度尺 + 墨黑主按钮 + 双列奶油统计卡
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int? _viewingWeek;
  int _slideDirection = 1;
  int _guideTab = 0; // 0: 宝宝发育, 1: 本周贴士

  static const _moodOptions = [
    '状态不错',
    '有点犯困',
    '胎动活跃',
    '腰酸背痛',
    '胃口很好',
  ];

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return '早安';
    if (hour < 14) return '午安';
    if (hour < 18) return '下午好';
    return '晚上好';
  }

  void _changeWeek(int nextWeek, int currentDisplay) {
    setState(() {
      _slideDirection = nextWeek >= currentDisplay ? 1 : -1;
      _viewingWeek = nextWeek;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(bumpAppProvider);
    final config = appState.config;
    final actualWeek = config.currentWeek.clamp(4, 40);
    final displayWeek = (_viewingWeek ?? actualWeek).clamp(4, 40);
    final isViewingCurrent = displayWeek == actualWeek;
    final displayDaysRemaining = isViewingCurrent
        ? config.daysRemaining
        : ((40 - displayWeek) * 7).clamp(0, 280);
    final milestone = PregnancyData.milestoneForWeek(displayWeek);

    final upcomingCheckups =
        appState.checkups.where((c) => !c.isCompleted).toList();
    final futureCheckups = upcomingCheckups
        .where((c) => c.weekNumber >= config.currentWeek)
        .toList();
    final CheckupItem? nextCheckup = futureCheckups.isNotEmpty
        ? futureCheckups.first
        : (upcomingCheckups.isNotEmpty ? upcomingCheckups.first : null);

    final todayKicks = appState.kickSessions.where((s) {
      final now = DateTime.now();
      return s.startTime.year == now.year &&
          s.startTime.month == now.month &&
          s.startTime.day == now.day;
    }).fold<int>(0, (sum, s) => sum + s.effectiveCount);

    final completedHabits = appState.todayHabits.values.where((v) => v).length;
    final totalHabits = appState.todayHabits.length;

    int? daysUntilCheckup;
    if (nextCheckup?.scheduledDate != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final target = DateTime(
        nextCheckup!.scheduledDate!.year,
        nextCheckup.scheduledDate!.month,
        nextCheckup.scheduledDate!.day,
      );
      daysUntilCheckup = target.difference(today).inDays;
    }

    final width = MediaQuery.sizeOf(context).width;
    final gutter = width < 360
        ? 14.0
        : width > 716
            ? (width - 680) / 2
            : 20.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AmbientMeshBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 108),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1) Dawn Chapter 编辑式报头（问候 + 衬线日期标题 + 设置圆钮）
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_greeting()}，${config.nickname}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: context.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormat('yyyy年M月d日').format(DateTime.now()),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.serif(
                              26,
                              color: context.inkPrimary,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SpringTap(
                      onTap: () => context.push('/settings'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: context.inkCard,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: context.inkHairline,
                            width: 0.7,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (context.isDarkMode
                                      ? Colors.black
                                      : AppColors.warmShadow)
                                  .withAlpha(context.isDarkMode ? 90 : 18),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.gear_alt,
                              size: 14,
                              color: context.inkPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '设置',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: context.inkPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // 2) 招牌「发光章节封面」+ 左右孕周切换
                FadeSlideIn(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CreamCircleButton(
                            icon: CupertinoIcons.chevron_left,
                            size: 38,
                            onTap: displayWeek > 4
                                ? () => _changeWeek(displayWeek - 1, displayWeek)
                                : null,
                          ),
                          const SizedBox(width: 18),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            switchInCurve: Curves.easeOutCubic,
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: Offset(_slideDirection * 0.14, 0),
                                  end: Offset.zero,
                                ).animate(anim),
                                child: child,
                              ),
                            ),
                            child: DawnCoverArt(
                              key: ValueKey('cover-$displayWeek'),
                              week: displayWeek,
                              subtitle: milestone.sizeName,
                              width: width < 360 ? 124 : 146,
                            ),
                          ),
                          const SizedBox(width: 18),
                          CreamCircleButton(
                            icon: CupertinoIcons.chevron_right,
                            size: 38,
                            onTap: displayWeek < 40
                                ? () => _changeWeek(displayWeek + 1, displayWeek)
                                : null,
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // 居中衬线标题
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              '像${milestone.sizeName}一样大',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.serif(
                                25,
                                color: context.inkPrimary,
                                letterSpacing: -0.4,
                              ),
                            ),
                          ),
                          if (!isViewingCurrent) ...[
                            const SizedBox(width: 8),
                            SpringTap(
                              onTap: () => setState(() => _viewingWeek = null),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: context.inkPeachSoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  '回本周',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.ember,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '身长 ${milestone.lengthText} · 体重 ${milestone.weightText} · 预产期 ${DateFormat('MM.dd').format(config.dueDate)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: context.inkSecondary,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // 3) 招牌「40 周精细刻度尺」
                      WeekRuler(
                        currentWeek: displayWeek,
                        totalWeeks: 40,
                        leftLabel: isViewingCurrent
                            ? '孕 ${config.currentWeek} 周 + ${config.currentDayRemainder} 天'
                            : '预览 · 孕 $displayWeek 周',
                        rightLabel: displayDaysRemaining == 0
                            ? '足月预产期'
                            : isViewingCurrent
                                ? '距见面 $displayDaysRemaining 天'
                                : '距见面约 $displayDaysRemaining 天',
                      ),

                      const SizedBox(height: 14),

                      // 主操作墨黑胶囊 + 记宫缩次级胶囊
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 3,
                            child: InkPillButton(
                              label: '数胎动',
                              icon: CupertinoIcons.hand_draw,
                              trailingChevron: true,
                              height: 46,
                              onTap: () => context.push('/tools/kicks'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: SpringTap(
                              onTap: () => context.push('/tools/contractions'),
                              child: Container(
                                height: 46,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: context.inkCard,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: context.inkHairline,
                                    width: 0.8,
                                  ),
                                ),
                                child: Text(
                                  '记宫缩',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: context.inkPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // 4) Dawn Chapter 桃色引言条（宝宝发育 / 本周贴士）
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [context.inkPeachSoft, context.inkPeachTint],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border(
                      left: BorderSide(
                        color: AppColors.ember,
                        width: 2.8,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _MiniQuoteTab(
                            label: '宝宝发育',
                            selected: _guideTab == 0,
                            onTap: () => setState(() => _guideTab = 0),
                          ),
                          const SizedBox(width: 14),
                          _MiniQuoteTab(
                            label: '本周贴士',
                            selected: _guideTab == 1,
                            onTap: () => setState(() => _guideTab = 1),
                          ),
                          const Spacer(),
                          Text(
                            '今日胎动 $todayKicks 次',
                            style: TextStyle(
                              fontSize: 11,
                              color: context.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          _guideTab == 0
                              ? milestone.babyNote
                              : milestone.dadTip,
                          key: ValueKey('tip-$displayWeek-$_guideTab'),
                          style: AppType.serif(
                            15.5,
                            color: context.inkPrimary,
                            height: 1.5,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 5) 双列奶油统计卡（Dawn Chapter Signature: 灰字小标题 + 衬线大数字 + 视觉点阵）
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        radius: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '今日小满',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: context.inkSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$completedHabits/$totalHabits 项',
                              style: AppType.serif(
                                26,
                                color: context.inkPrimary,
                                tabular: true,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: List.generate(
                                totalHabits == 0 ? 4 : totalHabits,
                                (i) {
                                  final done = i < completedHabits;
                                  return Container(
                                    width: 15,
                                    height: 15,
                                    margin: const EdgeInsets.only(right: 6),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: done
                                          ? AppColors.ember
                                          : context.inkChip,
                                      border: Border.all(
                                        color: done
                                            ? AppColors.ember
                                            : context.inkHairline,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GlassCard(
                        onTap: () => context.push('/food-guide'),
                        padding: const EdgeInsets.all(16),
                        radius: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '饮食速查',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: context.inkSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '能不能吃',
                              style: AppType.serif(
                                22,
                                color: context.inkPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    '50+ 种食物红绿灯',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: context.inkSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // 6) 今日习惯打卡明细（干净无嵌套）
                if (appState.todayHabits.isNotEmpty) ...[
                  const SectionHeader(title: '日常清单'),
                  const SizedBox(height: 8),
                  GlassCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    radius: 24,
                    child: Column(
                      children: appState.todayHabits.entries.map((entry) {
                        return InkWell(
                          onTap: () => ref
                              .read(bumpAppProvider.notifier)
                              .toggleHabit(entry.key),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            child: Row(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 20,
                                  height: 20,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: entry.value
                                        ? AppColors.ember
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: entry.value
                                          ? AppColors.ember
                                          : context.inkMuted,
                                      width: 1.4,
                                    ),
                                  ),
                                  child: entry.value
                                      ? const Icon(
                                          CupertinoIcons.check_mark,
                                          size: 12,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: entry.value
                                          ? context.inkSecondary
                                          : context.inkPrimary,
                                      decoration: entry.value
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // 7) 今日状态标签
                const SectionHeader(title: '今日状态', actionLabel: '轻点记录'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _moodOptions.map((mood) {
                    final selected = appState.todayMoods.contains(mood);
                    return SpringTap(
                      onTap: () =>
                          ref.read(bumpAppProvider.notifier).toggleMood(mood),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? context.inkPillBg : context.inkChip,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          mood,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w500,
                            color: selected
                                ? context.inkPillFg
                                : context.inkBody,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // 8) 近期产检提示
                if (nextCheckup != null) ...[
                  const SizedBox(height: 18),
                  const SectionHeader(title: '下次产检'),
                  const SizedBox(height: 8),
                  GlassCard(
                    onTap: () => context.push('/checkups/${nextCheckup.id}'),
                    padding: const EdgeInsets.all(16),
                    radius: 24,
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: context.inkPeachSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '${nextCheckup.weekNumber}周',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ember,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nextCheckup.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: context.inkPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                nextCheckup.scheduledDate != null
                                    ? '预计 ${DateFormat('yyyy.MM.dd').format(nextCheckup.scheduledDate!)}'
                                        '${daysUntilCheckup != null && daysUntilCheckup >= 0 ? ' · 还有 $daysUntilCheckup 天' : ''}'
                                    : '点击查看产检参考值与 B 超估重',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.inkSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          CupertinoIcons.chevron_right,
                          size: 16,
                          color: context.inkMuted,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniQuoteTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MiniQuoteTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AppColors.ember : context.inkSecondary,
        ),
      ),
    );
  }
}
