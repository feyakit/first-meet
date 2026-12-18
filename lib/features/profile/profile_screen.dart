import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/services/app_state.dart';
import '../../core/services/app_update_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';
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
                const Text(
                  '我的',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),

                // 宝宝与家庭档案卡
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  radius: 22,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppColors.heroGradient,
                            ),
                            child: Text(
                              config.role == 'dad' ? '爸' : '妈',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${config.nickname} · ${config.babyNickname}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 15.5, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '孕 ${config.currentWeek} 周+${config.currentDayRemainder} 天 · 预产期 ${DateFormat('yyyy.MM.dd').format(config.dueDate)}',
                                  style: const TextStyle(
                                      fontSize: 11.5, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SoftSegmentedSwitch<String>(
                        items: const [('mom', '准妈妈视角'), ('dad', '准爸爸视角')],
                        selected: config.role,
                        onChanged: (role) {
                          ref.read(bumpAppProvider.notifier).updateConfig(
                                config.copyWith(
                                  role: role,
                                  nickname: role == 'mom' ? '准妈妈' : '准爸爸',
                                ),
                              );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),
                const SectionHeader(title: '孕期资产'),
                const SizedBox(height: 8),

                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  radius: 22,
                  child: Column(
                    children: [
                      _ProfileMenuRow(
                        icon: CupertinoIcons.square_list,
                        iconColor: AppColors.sageGreen,
                        iconBg: AppColors.sageSoft,
                        title: '待产包清单',
                        trailing: '已备 $bagChecked / $bagTotal',
                        onTap: () => context.push('/checklist-detail'),
                      ),
                      const Divider(height: 1),
                      _ProfileMenuRow(
                        icon: CupertinoIcons.book,
                        iconColor: AppColors.primaryCoral,
                        iconBg: AppColors.primarySoft,
                        title: '孕期日记',
                        trailing: '$diaryCount 篇记录',
                        onTap: () => context.push('/checklist-detail?tab=1'),
                      ),
                      const Divider(height: 1),
                      _ProfileMenuRow(
                        icon: CupertinoIcons.phone_fill,
                        iconColor: AppColors.alertRed,
                        iconBg: AppColors.alertSoft,
                        title: '住院紧急联系卡',
                        trailing: config.hospitalName.isEmpty
                            ? '待完善'
                            : config.hospitalName,
                        onTap: () => context.push('/emergency-card'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),
                const SectionHeader(title: '同步与偏好'),
                const SizedBox(height: 8),

                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  radius: 22,
                  child: Column(
                    children: [
                      _ProfileMenuRow(
                        icon: CupertinoIcons.cloud,
                        iconColor: AppColors.hazeBlue,
                        iconBg: AppColors.hazeSoft,
                        title: '夫妻双人同步 & 自定义 AI',
                        trailing: config.aiApiKey.isEmpty ? '去配置' : config.aiModel,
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
                        title: '检查在线更新',
                        trailing: _checkingUpdate
                            ? '检查中...'
                            : (_versionLabel.isEmpty ? '查看版本' : _versionLabel),
                        onTap: _handleCheckUpdate,
                      ),
                    ],
                  ),
                ),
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
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
            Text(
              trailing,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
