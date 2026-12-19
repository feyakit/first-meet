import '../../core/widgets/bay.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/services/app_state.dart';
import '../../core/services/app_update_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../core/widgets/update_dialog.dart';

/// Tab 4: 我的（标准母婴 App 个人中心：宝宝档案 + 待产包/日记/紧急卡 + 同步与设置）
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String _versionLabel = '';
  bool _checkingUpdate = false;

  @override
  void initState() {
    super.initState();
    AppUpdateService.getCurrentVersion().then((v) {
      if (mounted) setState(() => _versionLabel = 'v$v');
    });
  }

  Future<void> _handleCheckUpdate() async {
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);
    try {
      final info = await AppUpdateService.checkForUpdate();
      if (!mounted) return;
      if (info.hasUpdate) {
        await showAppUpdateDialog(context, info);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('当前已是最新版本 v${info.currentVersion}')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('检查更新失败，请检查网络后重试')),
      );
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(bumpAppProvider);
    final config = appState.config;
    final bagChecked = appState.checklist.where((e) => e.isChecked).length;
    final bagTotal = appState.checklist.length;
    final diaryCount = appState.diaryEntries.length;

    final width = MediaQuery.sizeOf(context).width;
    final gutter = width < 360
        ? 12.0
        : width > 716
            ? (width - 680) / 2
            : 18.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AmbientMeshBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PageHeading('我的', '家庭档案与偏好',
                    action: IconButton.filledTonal(
                        icon: const Icon(CupertinoIcons.calendar),
                        tooltip: '校准预产期',
                        onPressed: () async {
                          final now = DateTime.now();
                          final first = DateUtils.addDaysToDate(now, -20);
                          final last = DateUtils.addDaysToDate(now, 280);
                          final due = config.dueDate;
                          final date = await showDatePicker(
                              context: context,
                              helpText: '校准预产期',
                              firstDate: first,
                              lastDate: last,
                              initialDate:
                                  due.isBefore(first) || due.isAfter(last)
                                      ? now
                                      : due);
                          if (date == null || !context.mounted) return;
                          final ok = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                      title: const Text('更新预产期？'),
                                      content: Text(
                                          '预产期将改为 ${DateFormat('yyyy.MM.dd').format(date)}。未完成且未手动改期的日程会随之调整。'),
                                      actions: [
                                        TextButton(
                                            onPressed: () => Navigator.pop(ctx),
                                            child: const Text('取消')),
                                        FilledButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
                                            child: const Text('更新'))
                                      ]));
                          if (ok == true && mounted) {
                            await ref
                                .read(bumpAppProvider.notifier)
                                .changeDueDate(date);
                          }
                        })),
                FadeSlideIn(
                  child: GlassCard(
                    padding: const EdgeInsets.all(18),
                    radius: 26,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: context.inkPillBg,
                              ),
                              child: Text(
                                config.role == 'dad' ? '爸' : '妈',
                                style: AppType.serif(
                                  22,
                                  color: context.inkPillFg,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${config.nickname} · ${config.babyNickname}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppType.serif(
                                      20,
                                      color: context.inkPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '孕 ${config.currentWeek} 周+${config.currentDayRemainder} 天 · 距见面 ${config.daysRemaining} 天',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: context.inkSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '预产期 ${DateFormat('yyyy.MM.dd').format(config.dueDate)}',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: context.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SoftSegmentedSwitch<String>(
                          items: const [
                            ('mom', '准妈妈视角'),
                            ('dad', '准爸爸视角'),
                          ],
                          selected: config.role == 'dad' ? 'dad' : 'mom',
                          onChanged: (role) =>
                              ref.read(bumpAppProvider.notifier).updateConfig(
                                    config.copyWith(
                                      role: role,
                                      nickname: role == 'dad' ? '准爸爸' : '准妈妈',
                                    ),
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),
                const SectionHeader(title: '我的收藏'),
                const SizedBox(height: 10),

                // 双列奶油统计卡（灰字小标题 + 衬线大数字）
                FadeSlideIn(
                  delayMs: 80,
                  child: Row(
                    children: [
                      Expanded(
                        child: GlassCard(
                          onTap: () => context.push('/checklist-detail'),
                          padding: const EdgeInsets.all(16),
                          radius: 24,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '待产包清单',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: context.inkSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$bagChecked/$bagTotal',
                                style: AppType.serif(
                                  28,
                                  color: context.inkPrimary,
                                  tabular: true,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '点击勾选准备进度',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: context.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlassCard(
                          onTap: () => context.push('/checklist-detail?tab=1'),
                          padding: const EdgeInsets.all(16),
                          radius: 24,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '孕期日记',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: context.inkSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$diaryCount 篇',
                                style: AppType.serif(
                                  28,
                                  color: context.inkPrimary,
                                  tabular: true,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '记录此刻心情与瞬间',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: context.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 十月孕记 · 纪念册导出入口
                GlassCard(
                  onTap: () => context.push('/memory-book'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  radius: 22,
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: context.inkChip,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(CupertinoIcons.book_fill,
                            size: 16, color: context.inkPrimary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '生成十月孕记纪念册',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: context.inkPrimary,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              '汇总孕周里程碑、产检足迹与温暖日记',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: context.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(CupertinoIcons.chevron_right,
                          size: 14, color: context.inkMuted),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 住院紧急联系卡
                GlassCard(
                  onTap: () => context.push('/emergency-card'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  radius: 22,
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: context.inkPeachSoft,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(CupertinoIcons.phone_fill,
                            size: 16, color: AppColors.ember),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '住院紧急联系卡',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: context.inkPrimary,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              '血型、过敏史、产检医院与一键拨号',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: context.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        config.hospitalName.isEmpty
                            ? '待完善'
                            : config.hospitalName,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.inkSecondary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(CupertinoIcons.chevron_right,
                          size: 14, color: context.inkMuted),
                    ],
                  ),
                ),

                const SizedBox(height: 14),
                const SectionHeader(title: '同步与偏好'),
                const SizedBox(height: 8),

                GlassCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  radius: 22,
                  child: Column(
                    children: [
                      _ProfileMenuRow(
                        icon: CupertinoIcons.cloud,
                        iconColor: AppColors.hazeBlue,
                        iconBg: AppColors.hazeSoft,
                        title: '家庭同步、备份与 AI',
                        trailing: '设置',
                        onTap: () => context.push('/settings'),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.wheatSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(CupertinoIcons.moon,
                                  size: 17, color: AppColors.wheatGold),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                '夜间深色模式',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w500),
                              ),
                            ),
                            CupertinoSwitch(
                              value: config.darkMode,
                              activeTrackColor: AppColors.primaryCoral,
                              onChanged: (v) => ref
                                  .read(bumpAppProvider.notifier)
                                  .updateConfig(config.copyWith(darkMode: v)),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      _ProfileMenuRow(
                        icon: CupertinoIcons.arrow_down_circle,
                        iconColor: AppColors.sageGreen,
                        iconBg: AppColors.sageSoft,
                        title: AppUpdateService.preview ? '海湾体验版' : '检查在线更新',
                        trailing: _checkingUpdate
                            ? '检查中...'
                            : (_versionLabel.isEmpty ? '查看版本' : _versionLabel),
                        onTap: AppUpdateService.preview
                            ? () => showAboutDialog(
                                context: context,
                                applicationName: '小满孕记',
                                applicationVersion: _versionLabel)
                            : _handleCheckUpdate,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Text(
                    '小满孕记仅作家庭日常记录与健康参考，不替代医院临床诊断。',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: context.inkMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String trailing;
  final VoidCallback onTap;

  const _ProfileMenuRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
            Text(
              trailing,
              style:
                  const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(width: 4),
            const Icon(CupertinoIcons.chevron_right,
                size: 14, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
