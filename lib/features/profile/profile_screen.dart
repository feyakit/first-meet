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
                const Text(
                  '我的',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),

                // 艺术感渐变光晕宝宝与家庭档案 Hero 卡（与首页同源风格）
                FadeSlideIn(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFF8BA7),
                            Color(0xFFE683B3),
                            Color(0xFF939BFF),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryCoral.withAlpha(60),
                            blurRadius: 22,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -32,
                            top: -32,
                            child: Container(
                              width: 136,
                              height: 136,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withAlpha(32),
                                  width: 20,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 50,
                                      height: 50,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white.withAlpha(54),
                                        border: Border.all(
                                          color: Colors.white.withAlpha(140),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Text(
                                        config.role == 'dad' ? '爸' : '妈',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 19,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${config.nickname} · ${config.babyNickname}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 16.5,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '孕 ${config.currentWeek} 周+${config.currentDayRemainder} 天 · 距见面 ${config.daysRemaining} 天',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.white.withAlpha(230),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '预产期 ${DateFormat('yyyy.MM.dd').format(config.dueDate)}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.white.withAlpha(195),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(42),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: _HeroRoleTab(
                                          label: '准妈妈视角',
                                          selected: config.role != 'dad',
                                          onTap: () => ref
                                              .read(bumpAppProvider.notifier)
                                              .updateConfig(config.copyWith(
                                                  role: 'mom',
                                                  nickname: '准妈妈')),
                                        ),
                                      ),
                                      Expanded(
                                        child: _HeroRoleTab(
                                          label: '准爸爸视角',
                                          selected: config.role == 'dad',
                                          onTap: () => ref
                                              .read(bumpAppProvider.notifier)
                                              .updateConfig(config.copyWith(
                                                  role: 'dad',
                                                  nickname: '准爸爸')),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),
                const SectionHeader(title: '孕期资产'),
                const SizedBox(height: 8),

                // 双列渐变 Bento 资产卡片（待产包 + 孕期日记）
                FadeSlideIn(
                  delay: const Duration(milliseconds: 80),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ProfileBentoTile(
                          icon: CupertinoIcons.square_list,
                          title: '待产包清单',
                          subtitle: '已备 $bagChecked / $bagTotal 件',
                          gradient: const LinearGradient(
                            colors: [Color(0xFF42B893), Color(0xFF3DA68A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          onTap: () => context.push('/checklist-detail'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ProfileBentoTile(
                          icon: CupertinoIcons.book,
                          title: '孕期日记',
                          subtitle: '$diaryCount 篇温暖记录',
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF9A6C), Color(0xFFEC6E8D)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          onTap: () => context.push('/checklist-detail?tab=1'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // 住院紧急联系卡
                SpringTap(
                  onTap: () => context.push('/emergency-card'),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    radius: 20,
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.alertSoft,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(CupertinoIcons.phone_fill,
                              size: 17, color: AppColors.alertRed),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '住院紧急联系卡',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                              SizedBox(height: 1),
                              Text(
                                '血型、过敏史、产检医院与一键拨号',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          config.hospitalName.isEmpty
                              ? '待完善'
                              : config.hospitalName,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                        const SizedBox(width: 4),
                        const Icon(CupertinoIcons.chevron_right,
                            size: 14, color: AppColors.textMuted),
                      ],
                    ),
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

class _HeroRoleTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _HeroRoleTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SpringTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.primaryCoral : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _ProfileBentoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Gradient gradient;
  final VoidCallback onTap;

  const _ProfileBentoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SpringTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(24),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(52),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 18, color: Colors.white),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.white.withAlpha(225),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
