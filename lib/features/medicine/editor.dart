import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';
import 'medicine.dart';

class MedicineEditor extends StatefulWidget {
  final Medicine? initial;
  const MedicineEditor({super.key, this.initial});
  @override
  State<MedicineEditor> createState() => _Editor();
}

class _Editor extends State<MedicineEditor> {
  final form = GlobalKey<FormState>();
  late final original = widget.initial;
  late final name = TextEditingController(text: original?.name);
  late final dose = TextEditingController(text: original?.dose);
  late final note = TextEditingController(text: original?.note);
  late final stock = TextEditingController(text: original?.stock?.toString());
  late final low = TextEditingController(text: (original?.low ?? 3).toString());
  late final every =
      TextEditingController(text: (original?.interval ?? 2).toString());
  late bool repeat = original?.followUp ?? false;
  late final times = (original?.times ?? [480]).toSet();
  late final days = (original?.days ?? [1, 2, 3, 4, 5, 6, 7]).toSet();
  late int mode = (original?.interval ?? 1) > 1
      ? 2
      : days.length == 7
          ? 0
          : 1;
  late DateTime start = original?.start ?? dayOf(DateTime.now());
  late DateTime? end = original?.end, expiry = original?.expiry;

  @override
  void dispose() {
    for (final c in [name, dose, note, stock, low, every]) {
      c.dispose();
    }
    super.dispose();
  }

  void warn(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Future<void> pickTime([int? old]) async {
    final t = await showTimePicker(
        context: context,
        initialTime: old == null
            ? TimeOfDay.now()
            : TimeOfDay(hour: old ~/ 60, minute: old % 60),
        builder: (ctx, c) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
            child: c!));
    if (t == null || !mounted) return;
    final v = t.hour * 60 + t.minute;
    if (times.contains(v) && v != old) {
      warn('该时刻已经添加');
      return;
    }
    setState(() {
      times.remove(old);
      times.add(v);
    });
  }

  Widget date(String label, DateTime? value, void Function(DateTime?) save,
          {bool optional = true}) =>
      ListTile(
          contentPadding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          title: Text(label, style: const TextStyle(fontSize: 14)),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(
                value == null ? '未设置' : DateFormat('yyyy.MM.dd').format(value)),
            if (value != null && optional)
              IconButton(
                  tooltip: '清除$label',
                  onPressed: () => setState(() => save(null)),
                  icon: const Icon(Icons.clear, size: 18))
            else
              const Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Icon(Icons.calendar_month_outlined, size: 19))
          ]),
          onTap: () async {
            final result = await showDatePicker(
                context: context,
                initialDate: value ?? start,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100));
            if (mounted && result != null) setState(() => save(result));
          });

  Widget field(TextEditingController ctrl, String label,
          {bool required = false, bool number = false}) =>
      TextFormField(
          controller: ctrl,
          maxLength: number ? 5 : 60,
          keyboardType: number ? TextInputType.number : TextInputType.text,
          inputFormatters:
              number ? [FilteringTextInputFormatter.digitsOnly] : null,
          decoration: InputDecoration(labelText: label, counterText: ''),
          validator: (v) =>
              required && (v ?? '').trim().isEmpty ? '请填写$label' : null);

  void save() {
    if (!form.currentState!.validate() ||
        name.text.trim().isEmpty ||
        dose.text.trim().isEmpty) {
      warn('请检查药名和每次用量');
      return;
    }
    if (times.isEmpty) {
      warn('请至少添加一个时间');
      return;
    }
    if (mode == 1 && days.isEmpty) {
      warn('请选择星期');
      return;
    }
    final interval = mode == 2 ? (int.tryParse(every.text) ?? 0) : 1;
    if (mode == 2 && (interval < 2 || interval > 30)) {
      warn('间隔天数需在 2 至 30 天之间');
      return;
    }
    if (end != null && end!.isBefore(start)) {
      warn('结束日期不能早于开始日期');
      return;
    }
    Navigator.pop(
        context,
        Medicine(
            id: original?.id ?? const Uuid().v4(),
            name: name.text.trim(),
            dose: dose.text.trim(),
            note: note.text.trim(),
            times: times.toList()..sort(),
            days: mode == 1
                ? (days.toList()..sort())
                : const [1, 2, 3, 4, 5, 6, 7],
            interval: interval,
            start: start,
            end: end,
            expiry: expiry,
            enabled: original?.enabled ?? true,
            followUp: repeat,
            stock: int.tryParse(stock.text),
            low: int.tryParse(low.text) ?? 3));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          title: Text(original == null ? '添加用药计划' : '编辑用药计划'),
          actions: [TextButton(onPressed: save, child: const Text('保存'))]),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Form(
                      key: form,
                      child: ListView(
                          padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
                          children: [
                            Text('按医嘱填写，本应用只做提醒和记录。',
                                style: TextStyle(
                                    color: context.inkSecondary, fontSize: 13)),
                            const SizedBox(height: 12),
                            field(name, '药品或营养补充剂名称', required: true),
                            const SizedBox(height: 12),
                            field(dose, '每次用量（含单位）', required: true),
                            const SizedBox(height: 12),
                            field(note, '备注（选填）'),
                            const SizedBox(height: 20),
                            const SectionHeader(title: '提醒时间'),
                            const SizedBox(height: 10),
                            GlassCard(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Wrap(spacing: 8, runSpacing: 5, children: [
                                    for (final t in times.toList()..sort())
                                      InputChip(
                                          label: Text(clockText(t)),
                                          onPressed: () => pickTime(t),
                                          onDeleted: times.length > 1
                                              ? () => setState(
                                                  () => times.remove(t))
                                              : null),
                                    if (times.length < 8)
                                      ActionChip(
                                          avatar:
                                              const Icon(Icons.add, size: 17),
                                          label: const Text('加时间'),
                                          onPressed: pickTime)
                                  ]),
                                  const SizedBox(height: 10),
                                  SoftSegmentedSwitch<int>(
                                      items: const [
                                        (0, '每天'),
                                        (1, '按星期'),
                                        (2, '隔几天')
                                      ],
                                      selected: mode,
                                      onChanged: (v) =>
                                          setState(() => mode = v)),
                                  if (mode == 1)
                                    Wrap(spacing: 4, children: [
                                      for (int i = 1; i <= 7; i++)
                                        FilterChip(
                                            label: Text('周${'一二三四五六日'[i - 1]}'),
                                            selected: days.contains(i),
                                            onSelected: (on) => setState(() {
                                                  if (on) {
                                                    days.add(i);
                                                  } else {
                                                    days.remove(i);
                                                  }
                                                }))
                                    ]),
                                  if (mode == 2)
                                    Padding(
                                        padding: const EdgeInsets.only(top: 14),
                                        child: field(every, '每几天一次（2–30）',
                                            number: true)),
                                  date('开始日期', start, (d) => start = d!,
                                      optional: false),
                                  date('结束日期', end, (d) => end = d),
                                  SwitchListTile.adaptive(
                                      contentPadding: EdgeInsets.zero,
                                      value: repeat,
                                      onChanged: (v) =>
                                          setState(() => repeat = v),
                                      title: const Text('未打卡再提醒',
                                          style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600)),
                                      subtitle: const Text('15 分钟后再提醒一次')),
                                ])),
                            const SizedBox(height: 20),
                            const SectionHeader(title: '药品库存'),
                            const SizedBox(height: 10),
                            GlassCard(
                                child: Column(children: [
                              Row(children: [
                                Expanded(
                                    child: field(stock, '剩余次数', number: true)),
                                const SizedBox(width: 10),
                                Expanded(
                                    child: field(low, '低库存阈值', number: true))
                              ]),
                              const SizedBox(height: 10),
                              const Text('库存按可用次数管理。每次标记已服扣 1 次，撤销时返还。留空则不跟踪。',
                                  style: TextStyle(fontSize: 12, height: 1.5)),
                              date('有效期至', expiry, (d) => expiry = d),
                            ])),
                            const SizedBox(height: 18),
                            FilledButton(
                                onPressed: save, child: const Text('保存计划'))
                          ]))))));
}
