import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../services/app_update_service.dart';
import '../theme/app_theme.dart';

Future<void> showAppUpdateDialog(BuildContext context, AppUpdateInfo info) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    builder: (_) => _AppUpdateSheet(info: info),
  );
}

class _AppUpdateSheet extends StatefulWidget {
  final AppUpdateInfo info;
  const _AppUpdateSheet({required this.info});

  @override
  State<_AppUpdateSheet> createState() => _AppUpdateSheetState();
}

class _AppUpdateSheetState extends State<_AppUpdateSheet> {
  bool _downloading = false;
  double _progress = 0;
  int _receivedBytes = 0;
  int _totalBytes = 0;
  String? _downloadedPath;
  String? _statusText;
  String? _errorText;
  CancelToken? _cancelToken;

  @override
  void dispose() {
    _cancelToken?.cancel();
    super.dispose();
  }

  Future<void> _startDownload() async {
    setState(() {
      _downloading = true;
      _progress = 0;
      _receivedBytes = 0;
      _totalBytes = widget.info.apkSizeBytes;
      _errorText = null;
      _statusText = '正在连接下载服务器...';
    });

    final token = CancelToken();
    _cancelToken = token;

    try {
      final path = await AppUpdateService.downloadApk(
        widget.info,
        cancelToken: token,
        onProgress: (received, total) {
          if (!mounted) return;
          final effectiveTotal = total > 0 ? total : widget.info.apkSizeBytes;
          setState(() {
            _receivedBytes = received;
            _totalBytes = effectiveTotal;
            _progress =
                effectiveTotal > 0 ? (received / effectiveTotal).clamp(0.0, 1.0) : 0;
            _statusText = '正在下载安装包...';
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _downloadedPath = path;
        _progress = 1.0;
        _statusText = '下载完成，正在拉起安装...';
      });
      await _triggerInstall(path);
    } on DioException catch (e) {
      if (!mounted) return;
      if (CancelToken.isCancel(e)) {
        setState(() {
          _downloading = false;
          _statusText = null;
        });
      } else {
        setState(() {
          _downloading = false;
          _errorText = '下载失败，请检查网络后重试';
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _errorText = '升级过程出现异常，请稍后重试';
      });
    }
  }

  Future<void> _triggerInstall(String path) async {
    try {
      final res = await AppUpdateService.installApk(path);
      if (!mounted) return;
      if (res == 'need_permission') {
        setState(() {
          _statusText = '请在系统设置中开启「允许安装未知来源应用」，返回后点击下方按钮继续安装。';
        });
      } else if (res == 'ok') {
        setState(() {
          _statusText = '已拉起系统安装器，请按提示完成更新。';
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorText = '无法拉起系统安装器，请检查安装权限';
      });
    }
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkCard : Colors.white;
    final info = widget.info;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(isDark ? 90 : 28),
                blurRadius: 32,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      CupertinoIcons.arrow_down_circle_fill,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '发现新版本 ${info.tagName}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '当前 v${info.currentVersion} → 最新 v${info.latestVersion}'
                          '${info.formattedSize.isNotEmpty ? ' · ${info.formattedSize}' : ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxHeight: 150),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withAlpha(10)
                      : AppColors.surfaceTint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    info.releaseNotes,
                    style: const TextStyle(fontSize: 13, height: 1.5),
                  ),
                ),
              ),
              if (_downloading || _statusText != null || _errorText != null) ...[
                const SizedBox(height: 14),
                if (_downloading) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _progress > 0 ? _progress : null,
                      minHeight: 7,
                      backgroundColor: AppColors.primarySoft,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primaryCoral,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _statusText ?? '下载中...',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        _totalBytes > 0
                            ? '${(_progress * 100).toStringAsFixed(0)}% (${_formatBytes(_receivedBytes)} / ${_formatBytes(_totalBytes)})'
                            : _formatBytes(_receivedBytes),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryCoral,
                        ),
                      ),
                    ],
                  ),
                ] else if (_errorText != null) ...[
                  Text(
                    _errorText!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.alertRed,
                    ),
                  ),
                ] else if (_statusText != null) ...[
                  Text(
                    _statusText!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.sageGreen,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        if (_downloading) {
                          _cancelToken?.cancel();
                        }
                        Navigator.of(context).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(_downloading ? '取消下载' : '稍后再说'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _downloading
                          ? null
                          : () {
                              if (_downloadedPath != null) {
                                _triggerInstall(_downloadedPath!);
                              } else {
                                _startDownload();
                              }
                            },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        backgroundColor: AppColors.primaryCoral,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _downloading
                            ? '正在下载...'
                            : (_downloadedPath != null ? '立即安装' : '立即在线升级'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
