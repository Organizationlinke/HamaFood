// // // import 'package:flutter/material.dart';
// // // import 'package:flutter_riverpod/flutter_riverpod.dart';
// // // import 'package:go_router/go_router.dart';
// // // import 'package:hama_work/providers/providers.dart';
// // // import 'package:hama_work/services/localization.dart';
// // // import 'package:supabase_flutter/supabase_flutter.dart';
// // // import '../core/supabase_client.dart';
// // // import '../services/repository.dart';
// // // import '../widgets/app_scaffold.dart';
// // // import '../widgets/common.dart';

// // // class CleaningScreen extends ConsumerStatefulWidget {
// // //   const CleaningScreen({super.key});

// // //   @override
// // //   ConsumerState<CleaningScreen> createState() => _CleaningScreenState();
// // // }

// // // class _CleaningScreenState extends ConsumerState<CleaningScreen>
// // //     with SingleTickerProviderStateMixin {
// // //   late final TabController _tabs = TabController(length: 3, vsync: this);
// // //   bool _canView = false, _canEdit = false, _canManage = false, _checking = true;
// // //   DateTime _from = DateTime.now().subtract(const Duration(days: 29));
// // //   DateTime _to = DateTime.now();
// // //   DateTime _newReportDate = DateTime.now();

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadPermissions();
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _tabs.dispose();
// // //     super.dispose();
// // //   }

// // //   Future<void> _loadPermissions() async {
// // //     final repo = ref.read(repoProvider);
// // //     final values = await Future.wait([
// // //       repo.hasPermission('cleaning.view'),
// // //       repo.hasPermission('cleaning.edit_report'),
// // //       repo.hasPermission('cleaning.manage_items'),
// // //     ]);
// // //     if (mounted) {
// // //       setState(() {
// // //         _canView = values[0];
// // //         _canEdit = values[1];
// // //         _canManage = values[2];
// // //         _checking = false;
// // //       });
// // //     }
// // //   }

// // //   Future<List<Map<String, dynamic>>> _reports() async =>
// // //       (await supabase
// // //               .from('cleaning_reports')
// // //               .select('id,report_date,status,created_at')
// // //               .order('report_date', ascending: false)
// // //               .limit(90))
// // //           .map((e) => Map<String, dynamic>.from(e))
// // //           .toList();

// // //   Future<List<Map<String, dynamic>>> _summary() async =>
// // //       (await supabase
// // //               .from('cleaning_daily_summary')
// // //               .select()
// // //               .gte('report_date', _from.toIso8601String().substring(0, 10))
// // //               .lte('report_date', _to.toIso8601String().substring(0, 10))
// // //               .order('report_date'))
// // //           .map((e) => Map<String, dynamic>.from(e))
// // //           .toList();

// // //   Future<void> _selectNewReportDate() async {
// // //     final selected = await showDatePicker(
// // //       context: context,
// // //       initialDate: _newReportDate,
// // //       firstDate: DateTime(2020),
// // //       lastDate: DateTime(2100),
// // //       helpText: 'اختر تاريخ تقرير النظافة',
// // //       confirmText: 'اعتماد التاريخ',
// // //       cancelText: 'إلغاء',
// // //     );
// // //     if (selected != null && mounted) {
// // //       setState(() {
// // //         _newReportDate = DateTime(
// // //           selected.year,
// // //           selected.month,
// // //           selected.day,
// // //         );
// // //       });
// // //     }
// // //   }

// // //   Future<void> _createReport() async {
// // //     try {
// // //       final reportDate =
// // //           '${_newReportDate.year.toString().padLeft(4, '0')}-'
// // //           '${_newReportDate.month.toString().padLeft(2, '0')}-'
// // //           '${_newReportDate.day.toString().padLeft(2, '0')}';
// // //       final id = await supabase.rpc(
// // //         'create_cleaning_report',
// // //         params: {'p_report_date': reportDate},
// // //       );
// // //       if (mounted) context.push('/cleaning/report/$id');
// // //     } catch (e) {
// // //       _toast('تعذر إنشاء التقرير: $e');
// // //     }
// // //   }

// // //   Widget _newReportDateSelector() => Padding(
// // //         padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
// // //         child: Row(
// // //           children: [
// // //             const Icon(Icons.calendar_month_outlined),
// // //             const SizedBox(width: 8),
// // //             const Expanded(
// // //               child: Text(
// // //                 'تاريخ التقرير الجديد',
// // //                 style: TextStyle(fontWeight: FontWeight.w600),
// // //               ),
// // //             ),
// // //             OutlinedButton.icon(
// // //               onPressed: _selectNewReportDate,
// // //               icon: const Icon(Icons.edit_calendar_outlined),
// // //               label: Text(_date(_newReportDate)),
// // //             ),
// // //           ],
// // //         ),
// // //       );

// // //   void _toast(String s) =>
// // //       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     if (_checking) {
// // //       return const AppScaffold(
// // //         title: 'إدارة النظافة والاستلام',
// // //         body: Center(child: CircularProgressIndicator()),
// // //       );
// // //     }
// // //     if (!_canView && !_canManage) {
// // //       return const AppScaffold(
// // //         title: 'إدارة النظافة والاستلام',
// // //         body: Center(child: T('ليس لديك صلاحية عرض هذه الشاشة')),
// // //       );
// // //     }
// // //     return AppScaffold(
// // //       title: 'إدارة النظافة والاستلام',
// // //       actions: [
// // //         if (_canManage)
// // //           IconButton(
// // //             tooltip: 'تعريف الأماكن والبنود',
// // //             onPressed: () => context.push('/cleaning/admin'),
// // //             icon: const Icon(Icons.settings_suggest),
// // //           )
// // //       ],
// // //       body: Column(
// // //         children: [
// // //           if (_canEdit) _newReportDateSelector(),
// // //           Material(
// // //             color: Theme.of(context).colorScheme.surface,
// // //             child: TabBar(
// // //               controller: _tabs,
// // //               isScrollable: true,
// // //               tabs: const [
// // //                 Tab(
// // //                   text: 'التقارير اليومية',
// // //                   icon: Icon(Icons.fact_check_outlined),
// // //                 ),
// // //                 Tab(
// // //                   text: 'مؤشرات النظافة',
// // //                   icon: Icon(Icons.insights),
// // //                 ),
// // //                 Tab(
// // //                   text: 'المشكلات المتكررة',
// // //                   icon: Icon(Icons.repeat),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //           Expanded(
// // //             child: TabBarView(
// // //               controller: _tabs,
// // //               children: [
// // //                 _reportsTab(),
// // //                 _analyticsTab(),
// // //                 _repeatedTab(),
// // //               ],
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //       floatingActionButton: _canEdit
// // //           ? FloatingActionButton.extended(
// // //               onPressed: _createReport,
// // //               icon: const Icon(Icons.add),
// // //               label: const Text('إنشاء تقرير'),
// // //             )
// // //           : null,
// // //     );
// // //   }

// // //   Widget _reportsTab() => FutureBuilder<List<Map<String, dynamic>>>(
// // //         future: _reports(),
// // //         builder: (c, s) {
// // //           if (s.connectionState == ConnectionState.waiting) {
// // //             return const Center(child: CircularProgressIndicator());
// // //           }
// // //           if (s.hasError) return Center(child: Text('خطأ: ${s.error}'));
// // //           final rows = s.data ?? [];
// // //           if (rows.isEmpty) {
// // //             return const EmptyView(
// // //               'لا توجد تقارير نظافة حتى الآن',
// // //               icon: Icons.fact_check_outlined,
// // //             );
// // //           }
// // //           return ListView.separated(
// // //             padding: const EdgeInsets.all(14),
// // //             itemCount: rows.length,
// // //             separatorBuilder: (_, __) => const SizedBox(height: 8),
// // //             itemBuilder: (c, i) {
// // //               final r = rows[i];
// // //               return Card(
// // //                 child: ListTile(
// // //                   leading: const CircleAvatar(
// // //                     child: Icon(Icons.fact_check_outlined),
// // //                   ),
// // //                   title: Text('تقرير ${r['report_date']}'),
// // //                   subtitle: Text(
// // //                     r['status'] == 'submitted' ? 'تم الاعتماد' : 'مسودة',
// // //                   ),
// // //                   trailing: const Icon(Icons.chevron_right),
// // //                   onTap: () => context.push('/cleaning/report/${r['id']}'),
// // //                 ),
// // //               );
// // //             },
// // //           );
// // //         },
// // //       );

// // //   Widget _analyticsTab() => FutureBuilder<List<Map<String, dynamic>>>(
// // //         future: _summary(),
// // //         builder: (c, s) {
// // //           if (s.connectionState == ConnectionState.waiting) {
// // //             return const Center(child: CircularProgressIndicator());
// // //           }
// // //           if (s.hasError) return Center(child: Text('خطأ: ${s.error}'));
// // //           final rows = s.data ?? [];
// // //           final checks = rows.fold<int>(
// // //             0,
// // //             (a, r) => a + (r['total_checks'] as num? ?? 0).toInt(),
// // //           );
// // //           final clean = rows.fold<int>(
// // //             0,
// // //             (a, r) => a + (r['clean_checks'] as num? ?? 0).toInt(),
// // //           );
// // //           final pct = checks == 0 ? 0.0 : clean * 100 / checks;

// // //           return ListView(
// // //             padding: const EdgeInsets.all(16),
// // //             children: [
// // //               Row(
// // //                 children: [
// // //                   Expanded(
// // //                     child: OutlinedButton.icon(
// // //                       onPressed: () => _pickDate(true),
// // //                       icon: const Icon(Icons.date_range),
// // //                       label: Text('من ${_date(_from)}'),
// // //                     ),
// // //                   ),
// // //                   const SizedBox(width: 8),
// // //                   Expanded(
// // //                     child: OutlinedButton.icon(
// // //                       onPressed: () => _pickDate(false),
// // //                       icon: const Icon(Icons.event),
// // //                       label: Text('إلى ${_date(_to)}'),
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //               const SizedBox(height: 14),
// // //               _metric('نسبة النظافة الإجمالية', pct, Colors.teal),
// // //               const SizedBox(height: 8),
// // //               _metric('نسبة عدم المطابقة', 100 - pct, Colors.red),
// // //               const SizedBox(height: 18),
// // //               const Text(
// // //                 'الأداء اليومي',
// // //                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
// // //               ),
// // //               const SizedBox(height: 8),
// // //               ...rows.map(
// // //                 (r) => Card(
// // //                   child: ListTile(
// // //                     title: Text('${r['report_date']}'),
// // //                     subtitle: Text(
// // //                       'خط 1: ${r['line1_percent'] ?? 0}%  •  خط 2: ${r['line2_percent'] ?? 0}%',
// // //                     ),
// // //                     trailing: Text(
// // //                       '${r['overall_percent'] ?? 0}%',
// // //                       style: const TextStyle(
// // //                         fontWeight: FontWeight.bold,
// // //                         fontSize: 18,
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 ),
// // //               ),
// // //               if (rows.isEmpty)
// // //                 const EmptyView('لا توجد تقارير في هذه الفترة'),
// // //             ],
// // //           );
// // //         },
// // //       );

// // //   Widget _metric(String title, double value, Color color) => Card(
// // //         child: Padding(
// // //           padding: const EdgeInsets.all(16),
// // //           child: Column(
// // //             crossAxisAlignment: CrossAxisAlignment.start,
// // //             children: [
// // //               Text(title),
// // //               const SizedBox(height: 8),
// // //               Text(
// // //                 '${value.toStringAsFixed(2)}%',
// // //                 style: TextStyle(
// // //                   fontSize: 30,
// // //                   fontWeight: FontWeight.w900,
// // //                   color: color,
// // //                 ),
// // //               ),
// // //               const SizedBox(height: 8),
// // //               LinearProgressIndicator(
// // //                 value: (value / 100).clamp(0.0, 1.0),
// // //                 color: color,
// // //               ),
// // //             ],
// // //           ),
// // //         ),
// // //       );

// // //   Widget _repeatedTab() => FutureBuilder<List<Map<String, dynamic>>>(
// // //         future: supabase
// // //             .from('cleaning_repeated_items')
// // //             .select()
// // //             .order('failure_count', ascending: false)
// // //             .limit(100)
// // //             .then(
// // //               (v) => (v as List)
// // //                   .map((e) => Map<String, dynamic>.from(e))
// // //                   .toList(),
// // //             ),
// // //         builder: (c, s) {
// // //           if (s.connectionState == ConnectionState.waiting) {
// // //             return const Center(child: CircularProgressIndicator());
// // //           }
// // //           if (s.hasError) return Center(child: Text('خطأ: ${s.error}'));
// // //           final rows = s.data ?? [];
// // //           return ListView(
// // //             padding: const EdgeInsets.all(14),
// // //             children: [
// // //               const Text(
// // //                 'البنود التي سجلت عدم مطابقة',
// // //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// // //               ),
// // //               const SizedBox(height: 8),
// // //               ...rows.map(
// // //                 (r) => Card(
// // //                   child: ListTile(
// // //                     leading: CircleAvatar(
// // //                       backgroundColor: Colors.red.shade50,
// // //                       child: Text('${r['failure_count']}'),
// // //                     ),
// // //                     title: Text('${r['item_name_snapshot']}'),
// // //                     subtitle: Text(
// // //                       '${r['location_name_snapshot']} • خط ${r['line_number']} • آخر مشكلة: ${r['last_failure_date'] ?? '-'}',
// // //                     ),
// // //                     trailing: Text('${r['failure_rate']}%'),
// // //                   ),
// // //                 ),
// // //               ),
// // //               if (rows.isEmpty)
// // //                 const EmptyView('لا توجد حالات عدم مطابقة مسجلة'),
// // //             ],
// // //           );
// // //         },
// // //       );

// // //   Future<void> _pickDate(bool from) async {
// // //     final v = await showDatePicker(
// // //       context: context,
// // //       initialDate: from ? _from : _to,
// // //       firstDate: DateTime(2020),
// // //       lastDate: DateTime(2100),
// // //     );
// // //     if (v != null) {
// // //       setState(() => from ? _from = v : _to = v);
// // //     }
// // //   }

// // //   String _date(DateTime d) =>
// // //       '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
// // // }

// // // class CleaningReportScreen extends ConsumerStatefulWidget {
// // //   final String reportId;
// // //   const CleaningReportScreen({super.key, required this.reportId});

// // //   @override
// // //   ConsumerState<CleaningReportScreen> createState() =>
// // //       _CleaningReportScreenState();
// // // }

// // // class _CleaningReportScreenState extends ConsumerState<CleaningReportScreen> {
// // //   bool _canEdit = false, _loading = true, _saving = false, _savingDate = false;
// // //   List<Map<String, dynamic>> _rows = [];
// // //   final Map<String, bool> _original = {};
// // //   String _filter = 'all';
// // //   DateTime? _reportDate;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _init();
// // //   }

// // //   Future<void> _init() async {
// // //     _canEdit =
// // //         await ref.read(repoProvider).hasPermission('cleaning.edit_report');
// // //     await _load();
// // //   }

// // //   Future<void> _load() async {
// // //     try {
// // //       final report = await supabase
// // //           .from('cleaning_reports')
// // //           .select('id,report_date')
// // //           .eq('id', widget.reportId)
// // //           .single();

// // //       final v = await supabase
// // //           .from('cleaning_report_details')
// // //           .select()
// // //           .eq('report_id', widget.reportId)
// // //           .order('parent_sort_order_snapshot', ascending: true)
// // //           .order('location_sort_order_snapshot', ascending: true)
// // //           .order('item_sort_order_snapshot', ascending: true)
// // //           .order('line_number', ascending: true);
// // //       if (mounted) {
// // //         setState(() {
// // //           _reportDate = DateTime.parse(report['report_date'].toString());
// // //           _rows = (v as List).map((e) => Map<String, dynamic>.from(e)).toList();
// // //           _original
// // //             ..clear()
// // //             ..addEntries(
// // //               _rows.map(
// // //                 (r) => MapEntry(r['id'].toString(), r['is_clean'] == true),
// // //               ),
// // //             );
// // //         });
// // //       }
// // //     } catch (e) {
// // //       if (mounted) {
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           SnackBar(content: Text('$e')),
// // //         );
// // //       }
// // //     } finally {
// // //       if (mounted) setState(() => _loading = false);
// // //     }
// // //   }

// // //   String _formatDate(DateTime date) =>
// // //       '${date.day.toString().padLeft(2, '0')}/'
// // //       '${date.month.toString().padLeft(2, '0')}/'
// // //       '${date.year}';

// // //   String _databaseDate(DateTime date) =>
// // //       '${date.year.toString().padLeft(4, '0')}-'
// // //       '${date.month.toString().padLeft(2, '0')}-'
// // //       '${date.day.toString().padLeft(2, '0')}';

// // //   Future<void> _changeReportDate() async {
// // //     if (!_canEdit || _reportDate == null || _savingDate) return;

// // //     final selected = await showDatePicker(
// // //       context: context,
// // //       initialDate: _reportDate!,
// // //       firstDate: DateTime(2020),
// // //       lastDate: DateTime(2100),
// // //       helpText: 'تعديل تاريخ تقرير النظافة',
// // //       confirmText: 'حفظ التاريخ',
// // //       cancelText: 'إلغاء',
// // //     );
// // //     if (selected == null || !mounted) return;

// // //     final normalized = DateTime(selected.year, selected.month, selected.day);
// // //     if (normalized.year == _reportDate!.year &&
// // //         normalized.month == _reportDate!.month &&
// // //         normalized.day == _reportDate!.day) {
// // //       return;
// // //     }

// // //     setState(() => _savingDate = true);
// // //     try {
// // //       final newDate = _databaseDate(normalized);
// // //       final duplicate = await supabase
// // //           .from('cleaning_reports')
// // //           .select('id')
// // //           .eq('report_date', newDate)
// // //           .neq('id', widget.reportId)
// // //           .maybeSingle();

// // //       if (duplicate != null) {
// // //         throw Exception('يوجد تقرير آخر مسجل بهذا التاريخ بالفعل');
// // //       }

// // //       await supabase
// // //           .from('cleaning_reports')
// // //           .update({'report_date': newDate})
// // //           .eq('id', widget.reportId);

// // //       if (mounted) {
// // //         setState(() => _reportDate = normalized);
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           const SnackBar(content: Text('تم تعديل تاريخ التقرير بنجاح')),
// // //         );
// // //       }
// // //     } catch (e) {
// // //       if (mounted) {
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           SnackBar(content: Text('تعذر تعديل التاريخ: $e')),
// // //         );
// // //       }
// // //     } finally {
// // //       if (mounted) setState(() => _savingDate = false);
// // //     }
// // //   }

// // //   Widget _reportDateHeader() => Card(
// // //         margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
// // //         child: ListTile(
// // //           leading: const Icon(Icons.calendar_month_outlined),
// // //           title: const Text('تاريخ التقرير'),
// // //           subtitle: Text(
// // //             _reportDate == null
// // //                 ? 'جارٍ تحميل التاريخ...'
// // //                 : _formatDate(_reportDate!),
// // //             style: const TextStyle(fontWeight: FontWeight.bold),
// // //           ),
// // //           trailing: _canEdit
// // //               ? IconButton(
// // //                   tooltip: 'تعديل تاريخ التقرير',
// // //                   onPressed: _savingDate ? null : _changeReportDate,
// // //                   icon: _savingDate
// // //                       ? const SizedBox(
// // //                           width: 20,
// // //                           height: 20,
// // //                           child: CircularProgressIndicator(strokeWidth: 2),
// // //                         )
// // //                       : const Icon(Icons.edit_calendar_outlined),
// // //                 )
// // //               : null,
// // //         ),
// // //       );

// // //   Future<void> _toggle(Map<String, dynamic> row, bool value) async {
// // //     setState(() => row['is_clean'] = value);
// // //   }

// // //   Future<void> _save() async {
// // //     setState(() => _saving = true);
// // //     try {
// // //       for (final r in _rows) {
// // //         final id = r['id'].toString();
// // //         final v = r['is_clean'] == true;
// // //         if (_original[id] != v) {
// // //           await supabase.rpc('update_cleaning_status', params: {
// // //             'p_detail_id': id,
// // //             'p_is_clean': v,
// // //           });
// // //           _original[id] = v;
// // //         }
// // //       }
// // //       if (mounted) {
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           const SnackBar(content: Text('تم حفظ تقرير النظافة بنجاح')),
// // //         );
// // //       }
// // //     } catch (e) {
// // //       if (mounted) {
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           SnackBar(content: Text('تعذر حفظ بعض التعديلات: $e')),
// // //         );
// // //       }
// // //     } finally {
// // //       if (mounted) setState(() => _saving = false);
// // //     }
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     // Pair line 1 and line 2 for each checklist item. The database query
// // //     // orders the rows by the stored sort_order snapshot columns.
// // //     final groups =
// // //         <String, Map<String, Map<String, Map<String, dynamic>>>>{};

// // //     for (final row in _rows) {
// // //       final locationName = (row['location_name_snapshot'] ?? '').toString();
// // //       final parentName =
// // //           (row['parent_location_name_snapshot'] ?? locationName).toString();
// // //       final itemKey = (row['item_id'] ?? row['item_name_snapshot']).toString();

// // //       final locations = groups.putIfAbsent(
// // //         parentName,
// // //         () => <String, Map<String, Map<String, dynamic>>>{},
// // //       );
// // //       final items = locations.putIfAbsent(
// // //         locationName,
// // //         () => <String, Map<String, dynamic>>{},
// // //       );
// // //       final pair = items.putIfAbsent(
// // //         itemKey,
// // //         () => <String, dynamic>{
// // //           'item_name_snapshot': row['item_name_snapshot'],
// // //           'line1': null,
// // //           'line2': null,
// // //         },
// // //       );

// // //       if ((row['line_number'] as num?)?.toInt() == 1) {
// // //         pair['line1'] = row;
// // //       } else if ((row['line_number'] as num?)?.toInt() == 2) {
// // //         pair['line2'] = row;
// // //       }
// // //     }

// // //     // Keep both line columns visible when filtering by a failed/successful item.
// // //     final visibleGroups =
// // //         <String, Map<String, List<Map<String, dynamic>>>>{};
// // //     for (final parentEntry in groups.entries) {
// // //       final visibleLocations = <String, List<Map<String, dynamic>>>{};
// // //       for (final locationEntry in parentEntry.value.entries) {
// // //         final visibleItems = <Map<String, dynamic>>[];
// // //         for (final pair in locationEntry.value.values) {
// // //           final line1 = pair['line1'] as Map<String, dynamic>?;
// // //           final line2 = pair['line2'] as Map<String, dynamic>?;
// // //           final line1Clean = line1?['is_clean'] == true;
// // //           final line2Clean = line2?['is_clean'] == true;

// // //           final show = _filter == 'all' ||
// // //               (_filter == 'bad' && (!line1Clean || !line2Clean)) ||
// // //               (_filter == 'good' && line1Clean && line2Clean);
// // //           if (show) visibleItems.add(pair);
// // //         }
// // //         if (visibleItems.isNotEmpty) {
// // //           visibleLocations[locationEntry.key] = visibleItems;
// // //         }
// // //       }
// // //       if (visibleLocations.isNotEmpty) {
// // //         visibleGroups[parentEntry.key] = visibleLocations;
// // //       }
// // //     }

// // //     final total = _rows.length;
// // //     final good = _rows.where((r) => r['is_clean'] == true).length;
// // //     final pct = total == 0 ? 0.0 : good * 100 / total;

// // //     return AppScaffold(
// // //       title: 'تقرير النظافة اليومي',
// // //       showBack: true,
// // //       actions: [
// // //         if (_canEdit)
// // //           IconButton(
// // //             onPressed: _saving ? null : _save,
// // //             tooltip: 'حفظ التعديلات',
// // //             icon: _saving
// // //                 ? const SizedBox(
// // //                     width: 20,
// // //                     height: 20,
// // //                     child: CircularProgressIndicator(strokeWidth: 2),
// // //                   )
// // //                 : const Icon(Icons.save),
// // //           ),
// // //       ],
// // //       body: _loading
// // //           ? const Center(child: CircularProgressIndicator())
// // //           : Column(
// // //               children: [
// // //                 _reportDateHeader(),
// // //                 Padding(
// // //                   padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
// // //                   child: Column(
// // //                     children: [
// // //                       Row(
// // //                         children: [
// // //                           Expanded(
// // //                             child: Text(
// // //                               'نسبة النظافة',
// // //                               style: Theme.of(context).textTheme.titleMedium,
// // //                             ),
// // //                           ),
// // //                           Text(
// // //                             '${pct.toStringAsFixed(1)}%',
// // //                             style: const TextStyle(
// // //                               fontWeight: FontWeight.w900,
// // //                               fontSize: 22,
// // //                               color: Colors.teal,
// // //                             ),
// // //                           ),
// // //                         ],
// // //                       ),
// // //                       LinearProgressIndicator(value: pct / 100),
// // //                       const SizedBox(height: 10),
// // //                       _tableHeader(),
// // //                       const SizedBox(height: 8),
// // //                       SegmentedButton<String>(
// // //                         segments: const [
// // //                           ButtonSegment(value: 'all', label: Text('الكل')),
// // //                           ButtonSegment(value: 'bad', label: Text('غير مطابق')),
// // //                           ButtonSegment(value: 'good', label: Text('مطابق')),
// // //                         ],
// // //                         selected: {_filter},
// // //                         onSelectionChanged: (selection) =>
// // //                             setState(() => _filter = selection.first),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                 ),
// // //                 Expanded(
// // //                   child: ListView(
// // //                     padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
// // //                     children: visibleGroups.entries.map((parentEntry) {
// // //                       final childLocations = parentEntry.value;
// // //                       final hasSubLocations = childLocations.keys.any(
// // //                         (name) => name != parentEntry.key,
// // //                       );

// // //                       return Card(
// // //                         child: ExpansionTile(
// // //                           initiallyExpanded: true,
// // //                           title: Text(
// // //                             parentEntry.key,
// // //                             style: const TextStyle(fontWeight: FontWeight.bold),
// // //                           ),
// // //                           children: childLocations.entries.expand((locationEntry) {
// // //                             final pairs = locationEntry.value;
// // //                             if (!hasSubLocations ||
// // //                                 locationEntry.key == parentEntry.key) {
// // //                               return pairs.map(_pairedDetailRow);
// // //                             }

// // //                             return <Widget>[
// // //                               Padding(
// // //                                 padding: const EdgeInsetsDirectional.only(
// // //                                   start: 12,
// // //                                   end: 8,
// // //                                 ),
// // //                                 child: ExpansionTile(
// // //                                   initiallyExpanded: true,
// // //                                   dense: true,
// // //                                   title: Text(
// // //                                     locationEntry.key,
// // //                                     style: const TextStyle(
// // //                                       fontWeight: FontWeight.w600,
// // //                                     ),
// // //                                   ),
// // //                                   children: pairs.map(_pairedDetailRow).toList(),
// // //                                 ),
// // //                               ),
// // //                             ];
// // //                           }).toList(),
// // //                         ),
// // //                       );
// // //                     }).toList(),
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //     );
// // //   }

// // //   Widget _tableHeader() => Container(
// // //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// // //         decoration: BoxDecoration(
// // //           color: Theme.of(context).colorScheme.surfaceVariant,
// // //           borderRadius: BorderRadius.circular(8),
// // //         ),
// // //         child: const Row(
// // //           children: [
// // //             Expanded(
// // //               flex: 6,
// // //               child: Text(
// // //                 'بيان الفحص',
// // //                 style: TextStyle(fontWeight: FontWeight.bold),
// // //               ),
// // //             ),
// // //             Expanded(
// // //               flex: 2,
// // //               child: Center(
// // //                 child: Text(
// // //                   'خط 1',
// // //                   style: TextStyle(fontWeight: FontWeight.bold),
// // //                 ),
// // //               ),
// // //             ),
// // //             Expanded(
// // //               flex: 2,
// // //               child: Center(
// // //                 child: Text(
// // //                   'خط 2',
// // //                   style: TextStyle(fontWeight: FontWeight.bold),
// // //                 ),
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       );

// // //   Widget _pairedDetailRow(Map<String, dynamic> pair) => Padding(
// // //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
// // //         child: Row(
// // //           children: [
// // //             Expanded(
// // //               flex: 6,
// // //               child: Text(
// // //                 '${pair['item_name_snapshot']}',
// // //                 style: const TextStyle(fontSize: 13),
// // //               ),
// // //             ),
// // //             Expanded(
// // //               flex: 2,
// // //               child: Center(
// // //                 child: _lineCheckbox(pair['line1'] as Map<String, dynamic>?),
// // //               ),
// // //             ),
// // //             Expanded(
// // //               flex: 2,
// // //               child: Center(
// // //                 child: _lineCheckbox(pair['line2'] as Map<String, dynamic>?),
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       );

// // //   Widget _lineCheckbox(Map<String, dynamic>? row) {
// // //     if (row == null) return const SizedBox.shrink();
// // //     return Checkbox(
// // //       value: row['is_clean'] == true,
// // //       onChanged: _canEdit
// // //           ? (value) {
// // //               if (value != null) _toggle(row, value);
// // //             }
// // //           : null,
// // //       activeColor: Colors.teal,
// // //       visualDensity: VisualDensity.compact,
// // //       materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
// // //     );
// // //   }

// // // }

// // // class CleaningAdminScreen extends ConsumerStatefulWidget {
// // //   const CleaningAdminScreen({super.key});

// // //   @override
// // //   ConsumerState<CleaningAdminScreen> createState() =>
// // //       _CleaningAdminScreenState();
// // // }

// // // class _CleaningAdminScreenState extends ConsumerState<CleaningAdminScreen> {
// // //   List<Map<String, dynamic>> _locations = [];
// // //   String? _selected;
// // //   final _location = TextEditingController();
// // //   final _item = TextEditingController();
// // //   bool _loading = true, _allowed = false;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _check();
// // //   }

// // //   Future<void> _check() async {
// // //     _allowed =
// // //         await ref.read(repoProvider).hasPermission('cleaning.manage_items');
// // //     if (!_allowed) {
// // //       if (mounted) setState(() => _loading = false);
// // //       return;
// // //     }
// // //     await _load();
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _location.dispose();
// // //     _item.dispose();
// // //     super.dispose();
// // //   }

// // //   Future<void> _load() async {
// // //     final v = await supabase
// // //         .from('cleaning_locations')
// // //         .select()
// // //         .order('sort_order', ascending: true);
// // //     final fetched = (v as List)
// // //         .map((e) => Map<String, dynamic>.from(e))
// // //         .toList();

// // //     int orderOf(Map<String, dynamic> row) =>
// // //         (row['sort_order'] as num?)?.toInt() ?? 0;

// // //     int compareOrder(Map<String, dynamic> a, Map<String, dynamic> b) {
// // //       final byOrder = orderOf(a).compareTo(orderOf(b));
// // //       if (byOrder != 0) return byOrder;
// // //       return (a['name'] ?? '').toString().compareTo(
// // //             (b['name'] ?? '').toString(),
// // //           );
// // //     }

// // //     final roots = fetched.where((e) => e['parent_id'] == null).toList()
// // //       ..sort(compareOrder);
// // //     final orderedLocations = <Map<String, dynamic>>[];
// // //     for (final root in roots) {
// // //       orderedLocations.add(root);
// // //       final children = fetched
// // //           .where((e) => e['parent_id']?.toString() == root['id'].toString())
// // //           .toList()
// // //         ..sort(compareOrder);
// // //       orderedLocations.addAll(children);
// // //     }
// // //     // Preserve any orphaned rows instead of silently hiding them.
// // //     orderedLocations.addAll(
// // //       fetched.where((e) => !orderedLocations.any(
// // //             (added) => added['id'].toString() == e['id'].toString(),
// // //           )),
// // //     );

// // //     if (mounted) {
// // //       setState(() {
// // //         _locations = orderedLocations;
// // //         _loading = false;
// // //         _selected ??= _locations.isEmpty
// // //             ? null
// // //             : _locations.first['id'].toString();
// // //       });
// // //     }
// // //   }

// // //   Future<void> _addLocation() async {
// // //     if (_location.text.trim().isEmpty) return;

// // //     final nextOrder = _locations
// // //             .where((e) => e['parent_id']?.toString() == _selected)
// // //             .fold<int>(0, (current, e) {
// // //               final value = (e['sort_order'] as num?)?.toInt() ?? 0;
// // //               return value > current ? value : current;
// // //             }) +
// // //         1;

// // //     await supabase.from('cleaning_locations').insert({
// // //       'name': _location.text.trim(),
// // //       'parent_id': _selected,
// // //       'sort_order': nextOrder,
// // //     });
// // //     _location.clear();
// // //     await _load();
// // //   }

// // //   Future<void> _addItem() async {
// // //     if (_item.text.trim().isEmpty || _selected == null) return;
// // //     final current = _locations.firstWhere(
// // //       (e) => e['id'].toString() == _selected,
// // //       orElse: () => {},
// // //     );
// // //     if (current.isEmpty) return;

// // //     final target = current['parent_id'] == null
// // //         ? _selected
// // //         : current['id'].toString();
// // //     final existingItems = await supabase
// // //         .from('cleaning_items')
// // //         .select('sort_order')
// // //         .eq('location_id', target as Object);
// // //     final nextItemOrder = (existingItems as List).fold<int>(
// // //           0,
// // //           (current, item) {
// // //             final value = (item['sort_order'] as num?)?.toInt() ?? 0;
// // //             return value > current ? value : current;
// // //           },
// // //         ) +
// // //         1;

// // //     await supabase.from('cleaning_items').insert({
// // //       'location_id': target,
// // //       'item_name': _item.text.trim(),
// // //       'sort_order': nextItemOrder,
// // //     });
// // //     _item.clear();
// // //     if (mounted) {
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         const SnackBar(content: Text('تمت إضافة بند الفحص')),
// // //       );
// // //     }
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return AppScaffold(
// // //       title: 'تعريف الأماكن وبنود الفحص',
// // //       showBack: true,
// // //       body: _loading
// // //           ? const Center(child: CircularProgressIndicator())
// // //           : !_allowed
// // //               ? const Center(child: T('ليس لديك صلاحية إدارة التعريفات'))
// // //               : ListView(
// // //                   padding: const EdgeInsets.all(16),
// // //                   children: [
// // //                     const Text(
// // //                       'إضافة مكان رئيسي أو فرعي',
// // //                       style:
// // //                           TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// // //                     ),
// // //                     TextField(
// // //                       controller: _location,
// // //                       decoration: const InputDecoration(
// // //                         labelText: 'اسم المكان الجديد',
// // //                       ),
// // //                     ),
// // //                     DropdownButtonFormField<String?>(
// // //                       value: _selected,
// // //                       decoration: const InputDecoration(
// // //                         labelText: 'المكان الرئيسي الأب (اختياري)',
// // //                       ),
// // //                       items: [
// // //                         const DropdownMenuItem<String?>(
// // //                           value: null,
// // //                           child: Text('مكان رئيسي جديد'),
// // //                         ),
// // //                         ..._locations
// // //                             .where((e) => e['parent_id'] == null)
// // //                             .map(
// // //                               (e) => DropdownMenuItem<String?>(
// // //                                 value: e['id'].toString(),
// // //                                 child: Text(e['name'].toString()),
// // //                               ),
// // //                             ),
// // //                       ],
// // //                       onChanged: (v) => setState(() => _selected = v),
// // //                     ),
// // //                     const SizedBox(height: 8),
// // //                     FilledButton.icon(
// // //                       onPressed: _addLocation,
// // //                       icon: const Icon(Icons.add_location_alt),
// // //                       label: const Text('إضافة المكان'),
// // //                     ),
// // //                     const Divider(height: 32),
// // //                     const Text(
// // //                       'إضافة بند فحص',
// // //                       style:
// // //                           TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// // //                     ),
// // //                     DropdownButtonFormField<String?>(
// // //                       value: _selected,
// // //                       decoration: const InputDecoration(
// // //                         labelText: 'المكان المرتبط بالبند',
// // //                       ),
// // //                       items: _locations
// // //                           .map(
// // //                             (e) => DropdownMenuItem<String?>(
// // //                               value: e['id'].toString(),
// // //                               child: Text(e['name'].toString()),
// // //                             ),
// // //                           )
// // //                           .toList(),
// // //                       onChanged: (v) => setState(() => _selected = v),
// // //                     ),
// // //                     TextField(
// // //                       controller: _item,
// // //                       decoration: const InputDecoration(
// // //                         labelText: 'اسم بند الفحص',
// // //                       ),
// // //                     ),
// // //                     const SizedBox(height: 8),
// // //                     FilledButton.icon(
// // //                       onPressed: _addItem,
// // //                       icon: const Icon(Icons.add_task),
// // //                       label: const Text('إضافة البند'),
// // //                     ),
// // //                     const Divider(height: 32),
// // //                     const Text(
// // //                       'الأماكن المعرفة',
// // //                       style: TextStyle(fontWeight: FontWeight.bold),
// // //                     ),
// // //                     ..._locations.map(
// // //                       (e) => ListTile(
// // //                         leading: Icon(
// // //                           e['parent_id'] == null
// // //                               ? Icons.factory_outlined
// // //                               : Icons.subdirectory_arrow_right,
// // //                         ),
// // //                         title: Text(e['name'].toString()),
// // //                         subtitle: Text(
// // //                           e['is_active'] == true ? 'نشط' : 'موقوف',
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //     );
// // //   }
// // // }
// // import 'package:flutter/material.dart';
// // import 'package:flutter_riverpod/flutter_riverpod.dart';
// // import 'package:go_router/go_router.dart';
// // import 'package:hama_work/providers/providers.dart';
// // import 'package:hama_work/services/localization.dart';
// // import 'package:supabase_flutter/supabase_flutter.dart';
// // import '../core/supabase_client.dart';
// // import '../services/repository.dart';
// // import '../widgets/app_scaffold.dart';
// // import '../widgets/common.dart';

// // class CleaningScreen extends ConsumerStatefulWidget {
// //   const CleaningScreen({super.key});

// //   @override
// //   ConsumerState<CleaningScreen> createState() => _CleaningScreenState();
// // }

// // class _CleaningScreenState extends ConsumerState<CleaningScreen>
// //     with SingleTickerProviderStateMixin {
// //   late final TabController _tabs = TabController(length: 3, vsync: this);
// //   bool _canView = false, _canEdit = false, _canManage = false, _checking = true;
// //   DateTime _from = DateTime.now().subtract(const Duration(days: 29));
// //   DateTime _to = DateTime.now();
// //   DateTime _newReportDate = DateTime.now();

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadPermissions();
// //   }

// //   @override
// //   void dispose() {
// //     _tabs.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _loadPermissions() async {
// //     final repo = ref.read(repoProvider);
// //     final values = await Future.wait([
// //       repo.hasPermission('cleaning.view'),
// //       repo.hasPermission('cleaning.edit_report'),
// //       repo.hasPermission('cleaning.manage_items'),
// //     ]);
// //     if (mounted) {
// //       setState(() {
// //         _canView = values[0];
// //         _canEdit = values[1];
// //         _canManage = values[2];
// //         _checking = false;
// //       });
// //     }
// //   }

// //   Future<List<Map<String, dynamic>>> _reports() async => (await supabase
// //           .from('cleaning_reports')
// //           .select('id,report_date,status,created_at')
// //           .order('report_date', ascending: false)
// //           .limit(90))
// //       .map((e) => Map<String, dynamic>.from(e))
// //       .toList();

// //   Future<List<Map<String, dynamic>>> _summary() async => (await supabase
// //           .from('cleaning_daily_summary')
// //           .select()
// //           .gte('report_date', _from.toIso8601String().substring(0, 10))
// //           .lte('report_date', _to.toIso8601String().substring(0, 10))
// //           .order('report_date'))
// //       .map((e) => Map<String, dynamic>.from(e))
// //       .toList();

// //   Future<void> _selectNewReportDate() async {
// //     final selected = await showDatePicker(
// //       context: context,
// //       initialDate: _newReportDate,
// //       firstDate: DateTime(2020),
// //       lastDate: DateTime(2100),
// //       helpText: 'اختر تاريخ تقرير النظافة',
// //       confirmText: 'اعتماد التاريخ',
// //       cancelText: 'إلغاء',
// //     );
// //     if (selected != null && mounted) {
// //       setState(() {
// //         _newReportDate = DateTime(
// //           selected.year,
// //           selected.month,
// //           selected.day,
// //         );
// //       });
// //     }
// //   }

// //   Future<void> _createReport() async {
// //     try {
// //       final reportDate = '${_newReportDate.year.toString().padLeft(4, '0')}-'
// //           '${_newReportDate.month.toString().padLeft(2, '0')}-'
// //           '${_newReportDate.day.toString().padLeft(2, '0')}';
// //       final id = await supabase.rpc(
// //         'create_cleaning_report',
// //         params: {'p_report_date': reportDate},
// //       );
// //       if (mounted) context.push('/cleaning/report/$id');
// //     } catch (e) {
// //       _toast('تعذر إنشاء التقرير: $e');
// //     }
// //   }

// //   Widget _newReportDateSelector() => Padding(
// //         padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
// //         child: Row(
// //           children: [
// //             const Icon(Icons.calendar_month_outlined),
// //             const SizedBox(width: 8),
// //             const Expanded(
// //               child: Text(
// //                 'تاريخ التقرير الجديد',
// //                 style: TextStyle(fontWeight: FontWeight.w600),
// //               ),
// //             ),
// //             OutlinedButton.icon(
// //               onPressed: _selectNewReportDate,
// //               icon: const Icon(Icons.edit_calendar_outlined),
// //               label: Text(_date(_newReportDate)),
// //             ),
// //           ],
// //         ),
// //       );

// //   void _toast(String s) =>
// //       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

// //   @override
// //   Widget build(BuildContext context) {
// //     if (_checking) {
// //       return const AppScaffold(
// //         title: 'إدارة النظافة والاستلام',
// //         body: Center(child: CircularProgressIndicator()),
// //       );
// //     }
// //     if (!_canView && !_canManage) {
// //       return const AppScaffold(
// //         title: 'إدارة النظافة والاستلام',
// //         body: Center(child: T('ليس لديك صلاحية عرض هذه الشاشة')),
// //       );
// //     }
// //     return AppScaffold(
// //       title: 'إدارة النظافة والاستلام',
// //       actions: [
// //         if (_canManage)
// //           IconButton(
// //             tooltip: 'تعريف الأماكن والبنود',
// //             onPressed: () => context.push('/cleaning/admin'),
// //             icon: const Icon(Icons.settings_suggest),
// //           )
// //       ],
// //       body: Column(
// //         children: [
// //           if (_canEdit) _newReportDateSelector(),
// //           Material(
// //             color: Theme.of(context).colorScheme.surface,
// //             child: TabBar(
// //               controller: _tabs,
// //               isScrollable: true,
// //               tabs: const [
// //                 Tab(
// //                   text: 'التقارير اليومية',
// //                   icon: Icon(Icons.fact_check_outlined),
// //                 ),
// //                 Tab(
// //                   text: 'مؤشرات النظافة',
// //                   icon: Icon(Icons.insights),
// //                 ),
// //                 Tab(
// //                   text: 'المشكلات المتكررة',
// //                   icon: Icon(Icons.repeat),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           Expanded(
// //             child: TabBarView(
// //               controller: _tabs,
// //               children: [
// //                 _reportsTab(),
// //                 _analyticsTab(),
// //                 _repeatedTab(),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //       floatingActionButton: _canEdit
// //           ? FloatingActionButton.extended(
// //               onPressed: _createReport,
// //               icon: const Icon(Icons.add),
// //               label: const Text('إنشاء تقرير'),
// //             )
// //           : null,
// //     );
// //   }

// //   Widget _reportsTab() => FutureBuilder<List<Map<String, dynamic>>>(
// //         future: _reports(),
// //         builder: (c, s) {
// //           if (s.connectionState == ConnectionState.waiting) {
// //             return const Center(child: CircularProgressIndicator());
// //           }
// //           if (s.hasError) return Center(child: Text('خطأ: ${s.error}'));
// //           final rows = s.data ?? [];
// //           if (rows.isEmpty) {
// //             return const EmptyView(
// //               'لا توجد تقارير نظافة حتى الآن',
// //               icon: Icons.fact_check_outlined,
// //             );
// //           }
// //           return ListView.separated(
// //             padding: const EdgeInsets.all(14),
// //             itemCount: rows.length,
// //             separatorBuilder: (_, __) => const SizedBox(height: 8),
// //             itemBuilder: (c, i) {
// //               final r = rows[i];
// //               return Card(
// //                 child: ListTile(
// //                   leading: const CircleAvatar(
// //                     child: Icon(Icons.fact_check_outlined),
// //                   ),
// //                   title: Text('تقرير ${r['report_date']}'),
// //                   subtitle: Text(
// //                     r['status'] == 'submitted' ? 'تم الاعتماد' : 'مسودة',
// //                   ),
// //                   trailing: const Icon(Icons.chevron_right),
// //                   onTap: () => context.push('/cleaning/report/${r['id']}'),
// //                 ),
// //               );
// //             },
// //           );
// //         },
// //       );

// //   Widget _analyticsTab() => FutureBuilder<List<Map<String, dynamic>>>(
// //         future: _summary(),
// //         builder: (c, s) {
// //           if (s.connectionState == ConnectionState.waiting) {
// //             return const Center(child: CircularProgressIndicator());
// //           }
// //           if (s.hasError) return Center(child: Text('خطأ: ${s.error}'));
// //           final rows = s.data ?? [];
// //           final checks = rows.fold<int>(
// //             0,
// //             (a, r) => a + (r['total_checks'] as num? ?? 0).toInt(),
// //           );
// //           final clean = rows.fold<int>(
// //             0,
// //             (a, r) => a + (r['clean_checks'] as num? ?? 0).toInt(),
// //           );
// //           final pct = checks == 0 ? 0.0 : clean * 100 / checks;

// //           return ListView(
// //             padding: const EdgeInsets.all(16),
// //             children: [
// //               Row(
// //                 children: [
// //                   Expanded(
// //                     child: OutlinedButton.icon(
// //                       onPressed: () => _pickDate(true),
// //                       icon: const Icon(Icons.date_range),
// //                       label: Text('من ${_date(_from)}'),
// //                     ),
// //                   ),
// //                   const SizedBox(width: 8),
// //                   Expanded(
// //                     child: OutlinedButton.icon(
// //                       onPressed: () => _pickDate(false),
// //                       icon: const Icon(Icons.event),
// //                       label: Text('إلى ${_date(_to)}'),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //               const SizedBox(height: 14),
// //               _metric('نسبة النظافة الإجمالية', pct, Colors.teal),
// //               const SizedBox(height: 8),
// //               _metric('نسبة عدم المطابقة', 100 - pct, Colors.red),
// //               const SizedBox(height: 18),
// //               const Text(
// //                 'الأداء اليومي',
// //                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
// //               ),
// //               const SizedBox(height: 8),
// //               ...rows.map(
// //                 (r) => Card(
// //                   child: ListTile(
// //                     title: Text('${r['report_date']}'),
// //                     subtitle: Text(
// //                       'خط 1: ${r['line1_percent'] ?? 0}%  •  خط 2: ${r['line2_percent'] ?? 0}%',
// //                     ),
// //                     trailing: Text(
// //                       '${r['overall_percent'] ?? 0}%',
// //                       style: const TextStyle(
// //                         fontWeight: FontWeight.bold,
// //                         fontSize: 18,
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //               if (rows.isEmpty) const EmptyView('لا توجد تقارير في هذه الفترة'),
// //             ],
// //           );
// //         },
// //       );

// //   Widget _metric(String title, double value, Color color) => Card(
// //         child: Padding(
// //           padding: const EdgeInsets.all(16),
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Text(title),
// //               const SizedBox(height: 8),
// //               Text(
// //                 '${value.toStringAsFixed(2)}%',
// //                 style: TextStyle(
// //                   fontSize: 30,
// //                   fontWeight: FontWeight.w900,
// //                   color: color,
// //                 ),
// //               ),
// //               const SizedBox(height: 8),
// //               LinearProgressIndicator(
// //                 value: (value / 100).clamp(0.0, 1.0),
// //                 color: color,
// //               ),
// //             ],
// //           ),
// //         ),
// //       );

// //   Widget _repeatedTab() => FutureBuilder<List<Map<String, dynamic>>>(
// //         future: supabase
// //             .from('cleaning_repeated_items')
// //             .select()
// //             .order('last_failure_date', ascending: false)
// //             .order('failure_count', ascending: false)
// //             .limit(100)
// //             .then(
// //               (v) =>
// //                   (v as List).map((e) => Map<String, dynamic>.from(e)).toList(),
// //             ),
// //         builder: (c, s) {
// //           if (s.connectionState == ConnectionState.waiting) {
// //             return const Center(child: CircularProgressIndicator());
// //           }
// //           if (s.hasError) return Center(child: Text('خطأ: ${s.error}'));
// //           final rows = s.data ?? [];
// //           return ListView(
// //             padding: const EdgeInsets.all(14),
// //             children: [
// //               const Text(
// //                 'البنود التي سجلت عدم مطابقة',
// //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //               ),
// //               const SizedBox(height: 8),
// //               ...rows.map(
// //                 (r) => Card(
// //                   child: ListTile(
// //                     onTap: () => _showRepeatedFailureDates(r),
// //                     leading: CircleAvatar(
// //                       backgroundColor: Colors.red.shade50,
// //                       child: Text('${r['failure_count']}'),
// //                     ),
// //                     title: Text('${r['item_name_snapshot']}'),
// //                     subtitle: Text(
// //                       '${r['location_name_snapshot']} • خط ${r['line_number']} • آخر مشكلة: ${r['last_failure_date'] ?? '-'}',
// //                     ),
// //                     trailing: Row(
// //                       mainAxisSize: MainAxisSize.min,
// //                       children: [
// //                         Text('${r['failure_rate']}%'),
// //                         const SizedBox(width: 6),
// //                         const Icon(Icons.chevron_right),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //               if (rows.isEmpty)
// //                 const EmptyView('لا توجد حالات عدم مطابقة مسجلة'),
// //             ],
// //           );
// //         },
// //       );

// //   Future<void> _showRepeatedFailureDates(
// //     Map<String, dynamic> item,
// //   ) async {
// //     try {
// //       var detailsQuery = supabase
// //           .from('cleaning_report_details')
// //           .select('report_id')
// //           .eq('line_number', item['line_number'])
// //           .eq('is_clean', false);

// //       final itemId = item['item_id'];
// //       if (itemId != null) {
// //         detailsQuery = detailsQuery.eq('item_id', itemId);
// //       } else {
// //         detailsQuery = detailsQuery
// //             .eq('item_name_snapshot', item['item_name_snapshot'])
// //             .eq('location_name_snapshot', item['location_name_snapshot']);
// //       }

// //       final detailRows = await detailsQuery;
// //       final reportIds = (detailRows as List)
// //           .map((row) => row['report_id'].toString())
// //           .toSet()
// //           .toList();

// //       if (!mounted) return;

// //       if (reportIds.isEmpty) {
// //         await showDialog<void>(
// //           context: context,
// //           builder: (dialogContext) => AlertDialog(
// //             title: const Text('تواريخ تكرار المشكلة'),
// //             content: const Text('لا توجد تواريخ مسجلة لهذا البند.'),
// //             actions: [
// //               TextButton(
// //                 onPressed: () => Navigator.pop(dialogContext),
// //                 child: const Text('إغلاق'),
// //               ),
// //             ],
// //           ),
// //         );
// //         return;
// //       }

// //       final reports = await supabase
// //           .from('cleaning_reports')
// //           .select('id,report_date')
// //           .inFilter('id', reportIds)
// //           .order('report_date', ascending: false);

// //       if (!mounted) return;

// //       final dates = (reports as List)
// //           .map((row) => row['report_date'].toString())
// //           .toList();

// //       await showDialog<void>(
// //         context: context,
// //         builder: (dialogContext) => AlertDialog(
// //           title: const Text('تواريخ تكرار المشكلة'),
// //           content: SizedBox(
// //             width: double.maxFinite,
// //             height: dates.length > 5 ? 360 : dates.length * 52.0 + 110,
// //             child: Column(
// //               mainAxisSize: MainAxisSize.min,
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   '${item['item_name_snapshot']}',
// //                   style: const TextStyle(fontWeight: FontWeight.bold),
// //                 ),
// //                 const SizedBox(height: 4),
// //                 Text(
// //                   '${item['location_name_snapshot']} • خط ${item['line_number']}',
// //                   style: Theme.of(dialogContext).textTheme.bodySmall,
// //                 ),
// //                 const SizedBox(height: 12),
// //                 Text('عدد مرات عدم المطابقة: ${dates.length}'),
// //                 const Divider(),
// //                 Flexible(
// //                   child: ListView.separated(
// //                     shrinkWrap: true,
// //                     itemCount: dates.length,
// //                     separatorBuilder: (_, __) => const Divider(height: 1),
// //                     itemBuilder: (context, index) => ListTile(
// //                       dense: true,
// //                       leading: CircleAvatar(
// //                         radius: 14,
// //                         child: Text('${index + 1}'),
// //                       ),
// //                       title: Text(dates[index]),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           actions: [
// //             TextButton(
// //               onPressed: () => Navigator.pop(dialogContext),
// //               child: const Text('إغلاق'),
// //             ),
// //           ],
// //         ),
// //       );
// //     } catch (e) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('تعذر تحميل تواريخ تكرار المشكلة: $e')),
// //       );
// //     }
// //   }

// //   Future<void> _pickDate(bool from) async {
// //     final v = await showDatePicker(
// //       context: context,
// //       initialDate: from ? _from : _to,
// //       firstDate: DateTime(2020),
// //       lastDate: DateTime(2100),
// //     );
// //     if (v != null) {
// //       setState(() => from ? _from = v : _to = v);
// //     }
// //   }

// //   String _date(DateTime d) =>
// //       '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
// // }

// // class CleaningReportScreen extends ConsumerStatefulWidget {
// //   final String reportId;
// //   const CleaningReportScreen({super.key, required this.reportId});

// //   @override
// //   ConsumerState<CleaningReportScreen> createState() =>
// //       _CleaningReportScreenState();
// // }

// // class _CleaningReportScreenState extends ConsumerState<CleaningReportScreen> {
// //   bool _canEdit = false, _loading = true, _saving = false, _savingDate = false;
// //   List<Map<String, dynamic>> _rows = [];
// //   final Map<String, bool> _original = {};
// //   String _filter = 'all';
// //   DateTime? _reportDate;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _init();
// //   }

// //   Future<void> _init() async {
// //     _canEdit =
// //         await ref.read(repoProvider).hasPermission('cleaning.edit_report');
// //     await _load();
// //   }

// //   Future<void> _load() async {
// //     try {
// //       final report = await supabase
// //           .from('cleaning_reports')
// //           .select('id,report_date')
// //           .eq('id', widget.reportId)
// //           .single();

// //       final v = await supabase
// //           .from('cleaning_report_details')
// //           .select()
// //           .eq('report_id', widget.reportId)
// //           .order('parent_sort_order_snapshot', ascending: true)
// //           .order('location_sort_order_snapshot', ascending: true)
// //           .order('item_sort_order_snapshot', ascending: true)
// //           .order('line_number', ascending: true);
// //       if (mounted) {
// //         setState(() {
// //           _reportDate = DateTime.parse(report['report_date'].toString());
// //           _rows = (v as List).map((e) => Map<String, dynamic>.from(e)).toList();
// //           _original
// //             ..clear()
// //             ..addEntries(
// //               _rows.map(
// //                 (r) => MapEntry(r['id'].toString(), r['is_clean'] == true),
// //               ),
// //             );
// //         });
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text('$e')),
// //         );
// //       }
// //     } finally {
// //       if (mounted) setState(() => _loading = false);
// //     }
// //   }

// //   String _formatDate(DateTime date) => '${date.day.toString().padLeft(2, '0')}/'
// //       '${date.month.toString().padLeft(2, '0')}/'
// //       '${date.year}';

// //   String _databaseDate(DateTime date) =>
// //       '${date.year.toString().padLeft(4, '0')}-'
// //       '${date.month.toString().padLeft(2, '0')}-'
// //       '${date.day.toString().padLeft(2, '0')}';

// //   Future<void> _changeReportDate() async {
// //     if (!_canEdit || _reportDate == null || _savingDate) return;

// //     final selected = await showDatePicker(
// //       context: context,
// //       initialDate: _reportDate!,
// //       firstDate: DateTime(2020),
// //       lastDate: DateTime(2100),
// //       helpText: 'تعديل تاريخ تقرير النظافة',
// //       confirmText: 'حفظ التاريخ',
// //       cancelText: 'إلغاء',
// //     );
// //     if (selected == null || !mounted) return;

// //     final normalized = DateTime(selected.year, selected.month, selected.day);
// //     if (normalized.year == _reportDate!.year &&
// //         normalized.month == _reportDate!.month &&
// //         normalized.day == _reportDate!.day) {
// //       return;
// //     }

// //     setState(() => _savingDate = true);
// //     try {
// //       final newDate = _databaseDate(normalized);
// //       final duplicate = await supabase
// //           .from('cleaning_reports')
// //           .select('id')
// //           .eq('report_date', newDate)
// //           .neq('id', widget.reportId)
// //           .maybeSingle();

// //       if (duplicate != null) {
// //         throw Exception('يوجد تقرير آخر مسجل بهذا التاريخ بالفعل');
// //       }

// //       await supabase
// //           .from('cleaning_reports')
// //           .update({'report_date': newDate}).eq('id', widget.reportId);

// //       if (mounted) {
// //         setState(() => _reportDate = normalized);
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(content: Text('تم تعديل تاريخ التقرير بنجاح')),
// //         );
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text('تعذر تعديل التاريخ: $e')),
// //         );
// //       }
// //     } finally {
// //       if (mounted) setState(() => _savingDate = false);
// //     }
// //   }

// //   Widget _reportDateHeader() => Card(
// //         margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
// //         child: ListTile(
// //           leading: const Icon(Icons.calendar_month_outlined),
// //           title: const Text('تاريخ التقرير'),
// //           subtitle: Text(
// //             _reportDate == null
// //                 ? 'جارٍ تحميل التاريخ...'
// //                 : _formatDate(_reportDate!),
// //             style: const TextStyle(fontWeight: FontWeight.bold),
// //           ),
// //           trailing: _canEdit
// //               ? IconButton(
// //                   tooltip: 'تعديل تاريخ التقرير',
// //                   onPressed: _savingDate ? null : _changeReportDate,
// //                   icon: _savingDate
// //                       ? const SizedBox(
// //                           width: 20,
// //                           height: 20,
// //                           child: CircularProgressIndicator(strokeWidth: 2),
// //                         )
// //                       : const Icon(Icons.edit_calendar_outlined),
// //                 )
// //               : null,
// //         ),
// //       );

// //   Future<void> _toggle(Map<String, dynamic> row, bool value) async {
// //     setState(() => row['is_clean'] = value);
// //   }

// //   Future<void> _save() async {
// //     setState(() => _saving = true);
// //     try {
// //       for (final r in _rows) {
// //         final id = r['id'].toString();
// //         final v = r['is_clean'] == true;
// //         if (_original[id] != v) {
// //           await supabase.rpc('update_cleaning_status', params: {
// //             'p_detail_id': id,
// //             'p_is_clean': v,
// //           });
// //           _original[id] = v;
// //         }
// //       }
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(content: Text('تم حفظ تقرير النظافة بنجاح')),
// //         );
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text('تعذر حفظ بعض التعديلات: $e')),
// //         );
// //       }
// //     } finally {
// //       if (mounted) setState(() => _saving = false);
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     // Pair line 1 and line 2 for each checklist item. The database query
// //     // orders the rows by the stored sort_order snapshot columns.
// //     final groups = <String, Map<String, Map<String, Map<String, dynamic>>>>{};

// //     for (final row in _rows) {
// //       final locationName = (row['location_name_snapshot'] ?? '').toString();
// //       final parentName =
// //           (row['parent_location_name_snapshot'] ?? locationName).toString();
// //       final itemKey = (row['item_id'] ?? row['item_name_snapshot']).toString();

// //       final locations = groups.putIfAbsent(
// //         parentName,
// //         () => <String, Map<String, Map<String, dynamic>>>{},
// //       );
// //       final items = locations.putIfAbsent(
// //         locationName,
// //         () => <String, Map<String, dynamic>>{},
// //       );
// //       final pair = items.putIfAbsent(
// //         itemKey,
// //         () => <String, dynamic>{
// //           'item_name_snapshot': row['item_name_snapshot'],
// //           'line1': null,
// //           'line2': null,
// //         },
// //       );

// //       if ((row['line_number'] as num?)?.toInt() == 1) {
// //         pair['line1'] = row;
// //       } else if ((row['line_number'] as num?)?.toInt() == 2) {
// //         pair['line2'] = row;
// //       }
// //     }

// //     // Keep both line columns visible when filtering by a failed/successful item.
// //     final visibleGroups = <String, Map<String, List<Map<String, dynamic>>>>{};
// //     for (final parentEntry in groups.entries) {
// //       final visibleLocations = <String, List<Map<String, dynamic>>>{};
// //       for (final locationEntry in parentEntry.value.entries) {
// //         final visibleItems = <Map<String, dynamic>>[];
// //         for (final pair in locationEntry.value.values) {
// //           final line1 = pair['line1'] as Map<String, dynamic>?;
// //           final line2 = pair['line2'] as Map<String, dynamic>?;
// //           final line1Clean = line1?['is_clean'] == true;
// //           final line2Clean = line2?['is_clean'] == true;

// //           final show = _filter == 'all' ||
// //               (_filter == 'bad' && (!line1Clean || !line2Clean)) ||
// //               (_filter == 'good' && line1Clean && line2Clean);
// //           if (show) visibleItems.add(pair);
// //         }
// //         if (visibleItems.isNotEmpty) {
// //           visibleLocations[locationEntry.key] = visibleItems;
// //         }
// //       }
// //       if (visibleLocations.isNotEmpty) {
// //         visibleGroups[parentEntry.key] = visibleLocations;
// //       }
// //     }

// //     final total = _rows.length;
// //     final good = _rows.where((r) => r['is_clean'] == true).length;
// //     final pct = total == 0 ? 0.0 : good * 100 / total;

// //     return AppScaffold(
// //       title: 'تقرير النظافة اليومي',
// //       showBack: true,
// //       actions: [
// //         if (_canEdit)
// //           IconButton(
// //             onPressed: _saving ? null : _save,
// //             tooltip: 'حفظ التعديلات',
// //             icon: _saving
// //                 ? const SizedBox(
// //                     width: 20,
// //                     height: 20,
// //                     child: CircularProgressIndicator(strokeWidth: 2),
// //                   )
// //                 : const Icon(Icons.save),
// //           ),
// //       ],
// //       body: _loading
// //           ? const Center(child: CircularProgressIndicator())
// //           : Column(
// //               children: [
// //                 _reportDateHeader(),
// //                 Padding(
// //                   padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
// //                   child: Column(
// //                     children: [
// //                       Row(
// //                         children: [
// //                           Expanded(
// //                             child: Text(
// //                               'نسبة النظافة',
// //                               style: Theme.of(context).textTheme.titleMedium,
// //                             ),
// //                           ),
// //                           Text(
// //                             '${pct.toStringAsFixed(1)}%',
// //                             style: const TextStyle(
// //                               fontWeight: FontWeight.w900,
// //                               fontSize: 22,
// //                               color: Colors.teal,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                       LinearProgressIndicator(value: pct / 100),
// //                       const SizedBox(height: 10),
// //                       _tableHeader(),
// //                       const SizedBox(height: 8),
// //                       SegmentedButton<String>(
// //                         segments: const [
// //                           ButtonSegment(value: 'all', label: Text('الكل')),
// //                           ButtonSegment(value: 'bad', label: Text('غير مطابق')),
// //                           ButtonSegment(value: 'good', label: Text('مطابق')),
// //                         ],
// //                         selected: {_filter},
// //                         onSelectionChanged: (selection) =>
// //                             setState(() => _filter = selection.first),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 Expanded(
// //                   child: ListView(
// //                     padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
// //                     children: visibleGroups.entries.map((parentEntry) {
// //                       final childLocations = parentEntry.value;
// //                       final hasSubLocations = childLocations.keys.any(
// //                         (name) => name != parentEntry.key,
// //                       );

// //                       return Card(
// //                         child: ExpansionTile(
// //                           initiallyExpanded: true,
// //                           title: Text(
// //                             parentEntry.key,
// //                             style: const TextStyle(fontWeight: FontWeight.bold),
// //                           ),
// //                           children:
// //                               childLocations.entries.expand((locationEntry) {
// //                             final pairs = locationEntry.value;
// //                             if (!hasSubLocations ||
// //                                 locationEntry.key == parentEntry.key) {
// //                               return pairs.map(_pairedDetailRow);
// //                             }

// //                             return <Widget>[
// //                               Padding(
// //                                 padding: const EdgeInsetsDirectional.only(
// //                                   start: 12,
// //                                   end: 8,
// //                                 ),
// //                                 child: ExpansionTile(
// //                                   initiallyExpanded: true,
// //                                   dense: true,
// //                                   title: Text(
// //                                     locationEntry.key,
// //                                     style: const TextStyle(
// //                                       fontWeight: FontWeight.w600,
// //                                     ),
// //                                   ),
// //                                   children:
// //                                       pairs.map(_pairedDetailRow).toList(),
// //                                 ),
// //                               ),
// //                             ];
// //                           }).toList(),
// //                         ),
// //                       );
// //                     }).toList(),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //     );
// //   }

// //   Widget _tableHeader() => Container(
// //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// //         decoration: BoxDecoration(
// //           color: Theme.of(context).colorScheme.surfaceVariant,
// //           borderRadius: BorderRadius.circular(8),
// //         ),
// //         child: const Row(
// //           children: [
// //             Expanded(
// //               flex: 6,
// //               child: Text(
// //                 'بيان الفحص',
// //                 style: TextStyle(fontWeight: FontWeight.bold),
// //               ),
// //             ),
// //             Expanded(
// //               flex: 2,
// //               child: Center(
// //                 child: Text(
// //                   'خط 1',
// //                   style: TextStyle(fontWeight: FontWeight.bold),
// //                 ),
// //               ),
// //             ),
// //             Expanded(
// //               flex: 2,
// //               child: Center(
// //                 child: Text(
// //                   'خط 2',
// //                   style: TextStyle(fontWeight: FontWeight.bold),
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //       );

// //   Widget _pairedDetailRow(Map<String, dynamic> pair) => Padding(
// //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
// //         child: Row(
// //           children: [
// //             Expanded(
// //               flex: 6,
// //               child: Text(
// //                 '${pair['item_name_snapshot']}',
// //                 style: const TextStyle(fontSize: 13),
// //               ),
// //             ),
// //             Expanded(
// //               flex: 2,
// //               child: Center(
// //                 child: _lineCheckbox(pair['line1'] as Map<String, dynamic>?),
// //               ),
// //             ),
// //             Expanded(
// //               flex: 2,
// //               child: Center(
// //                 child: _lineCheckbox(pair['line2'] as Map<String, dynamic>?),
// //               ),
// //             ),
// //           ],
// //         ),
// //       );

// //   Widget _lineCheckbox(Map<String, dynamic>? row) {
// //     if (row == null) return const SizedBox.shrink();
// //     return Checkbox(
// //       value: row['is_clean'] == true,
// //       onChanged: _canEdit
// //           ? (value) {
// //               if (value != null) _toggle(row, value);
// //             }
// //           : null,
// //       activeColor: Colors.teal,
// //       visualDensity: VisualDensity.compact,
// //       materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
// //     );
// //   }
// // }

// // class CleaningAdminScreen extends ConsumerStatefulWidget {
// //   const CleaningAdminScreen({super.key});

// //   @override
// //   ConsumerState<CleaningAdminScreen> createState() =>
// //       _CleaningAdminScreenState();
// // }

// // class _CleaningAdminScreenState extends ConsumerState<CleaningAdminScreen> {
// //   List<Map<String, dynamic>> _locations = [];
// //   String? _selected;
// //   final _location = TextEditingController();
// //   final _item = TextEditingController();
// //   bool _loading = true, _allowed = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _check();
// //   }

// //   Future<void> _check() async {
// //     _allowed =
// //         await ref.read(repoProvider).hasPermission('cleaning.manage_items');
// //     if (!_allowed) {
// //       if (mounted) setState(() => _loading = false);
// //       return;
// //     }
// //     await _load();
// //   }

// //   @override
// //   void dispose() {
// //     _location.dispose();
// //     _item.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _load() async {
// //     final v = await supabase
// //         .from('cleaning_locations')
// //         .select()
// //         .order('sort_order', ascending: true);
// //     final fetched =
// //         (v as List).map((e) => Map<String, dynamic>.from(e)).toList();

// //     int orderOf(Map<String, dynamic> row) =>
// //         (row['sort_order'] as num?)?.toInt() ?? 0;

// //     int compareOrder(Map<String, dynamic> a, Map<String, dynamic> b) {
// //       final byOrder = orderOf(a).compareTo(orderOf(b));
// //       if (byOrder != 0) return byOrder;
// //       return (a['name'] ?? '').toString().compareTo(
// //             (b['name'] ?? '').toString(),
// //           );
// //     }

// //     final roots = fetched.where((e) => e['parent_id'] == null).toList()
// //       ..sort(compareOrder);
// //     final orderedLocations = <Map<String, dynamic>>[];
// //     for (final root in roots) {
// //       orderedLocations.add(root);
// //       final children = fetched
// //           .where((e) => e['parent_id']?.toString() == root['id'].toString())
// //           .toList()
// //         ..sort(compareOrder);
// //       orderedLocations.addAll(children);
// //     }
// //     // Preserve any orphaned rows instead of silently hiding them.
// //     orderedLocations.addAll(
// //       fetched.where((e) => !orderedLocations.any(
// //             (added) => added['id'].toString() == e['id'].toString(),
// //           )),
// //     );

// //     if (mounted) {
// //       setState(() {
// //         _locations = orderedLocations;
// //         _loading = false;
// //         _selected ??=
// //             _locations.isEmpty ? null : _locations.first['id'].toString();
// //       });
// //     }
// //   }

// //   Future<void> _addLocation() async {
// //     if (_location.text.trim().isEmpty) return;

// //     final nextOrder = _locations
// //             .where((e) => e['parent_id']?.toString() == _selected)
// //             .fold<int>(0, (current, e) {
// //           final value = (e['sort_order'] as num?)?.toInt() ?? 0;
// //           return value > current ? value : current;
// //         }) +
// //         1;

// //     await supabase.from('cleaning_locations').insert({
// //       'name': _location.text.trim(),
// //       'parent_id': _selected,
// //       'sort_order': nextOrder,
// //     });
// //     _location.clear();
// //     await _load();
// //   }

// //   Future<void> _addItem() async {
// //     if (_item.text.trim().isEmpty || _selected == null) return;
// //     final current = _locations.firstWhere(
// //       (e) => e['id'].toString() == _selected,
// //       orElse: () => {},
// //     );
// //     if (current.isEmpty) return;

// //     final target =
// //         current['parent_id'] == null ? _selected : current['id'].toString();
// //     final existingItems = await supabase
// //         .from('cleaning_items')
// //         .select('sort_order')
// //         .eq('location_id', target as Object);
// //     final nextItemOrder = (existingItems as List).fold<int>(
// //           0,
// //           (current, item) {
// //             final value = (item['sort_order'] as num?)?.toInt() ?? 0;
// //             return value > current ? value : current;
// //           },
// //         ) +
// //         1;

// //     await supabase.from('cleaning_items').insert({
// //       'location_id': target,
// //       'item_name': _item.text.trim(),
// //       'sort_order': nextItemOrder,
// //     });
// //     _item.clear();
// //     if (mounted) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text('تمت إضافة بند الفحص')),
// //       );
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return AppScaffold(
// //       title: 'تعريف الأماكن وبنود الفحص',
// //       showBack: true,
// //       body: _loading
// //           ? const Center(child: CircularProgressIndicator())
// //           : !_allowed
// //               ? const Center(child: T('ليس لديك صلاحية إدارة التعريفات'))
// //               : ListView(
// //                   padding: const EdgeInsets.all(16),
// //                   children: [
// //                     const Text(
// //                       'إضافة مكان رئيسي أو فرعي',
// //                       style:
// //                           TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //                     ),
// //                     TextField(
// //                       controller: _location,
// //                       decoration: const InputDecoration(
// //                         labelText: 'اسم المكان الجديد',
// //                       ),
// //                     ),
// //                     DropdownButtonFormField<String?>(
// //                       value: _selected,
// //                       decoration: const InputDecoration(
// //                         labelText: 'المكان الرئيسي الأب (اختياري)',
// //                       ),
// //                       items: [
// //                         const DropdownMenuItem<String?>(
// //                           value: null,
// //                           child: Text('مكان رئيسي جديد'),
// //                         ),
// //                         ..._locations.where((e) => e['parent_id'] == null).map(
// //                               (e) => DropdownMenuItem<String?>(
// //                                 value: e['id'].toString(),
// //                                 child: Text(e['name'].toString()),
// //                               ),
// //                             ),
// //                       ],
// //                       onChanged: (v) => setState(() => _selected = v),
// //                     ),
// //                     const SizedBox(height: 8),
// //                     FilledButton.icon(
// //                       onPressed: _addLocation,
// //                       icon: const Icon(Icons.add_location_alt),
// //                       label: const Text('إضافة المكان'),
// //                     ),
// //                     const Divider(height: 32),
// //                     const Text(
// //                       'إضافة بند فحص',
// //                       style:
// //                           TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //                     ),
// //                     DropdownButtonFormField<String?>(
// //                       value: _selected,
// //                       decoration: const InputDecoration(
// //                         labelText: 'المكان المرتبط بالبند',
// //                       ),
// //                       items: _locations
// //                           .map(
// //                             (e) => DropdownMenuItem<String?>(
// //                               value: e['id'].toString(),
// //                               child: Text(e['name'].toString()),
// //                             ),
// //                           )
// //                           .toList(),
// //                       onChanged: (v) => setState(() => _selected = v),
// //                     ),
// //                     TextField(
// //                       controller: _item,
// //                       decoration: const InputDecoration(
// //                         labelText: 'اسم بند الفحص',
// //                       ),
// //                     ),
// //                     const SizedBox(height: 8),
// //                     FilledButton.icon(
// //                       onPressed: _addItem,
// //                       icon: const Icon(Icons.add_task),
// //                       label: const Text('إضافة البند'),
// //                     ),
// //                     const Divider(height: 32),
// //                     const Text(
// //                       'الأماكن المعرفة',
// //                       style: TextStyle(fontWeight: FontWeight.bold),
// //                     ),
// //                     ..._locations.map(
// //                       (e) => ListTile(
// //                         leading: Icon(
// //                           e['parent_id'] == null
// //                               ? Icons.factory_outlined
// //                               : Icons.subdirectory_arrow_right,
// //                         ),
// //                         title: Text(e['name'].toString()),
// //                         subtitle: Text(
// //                           e['is_active'] == true ? 'نشط' : 'موقوف',
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:hama_work/providers/providers.dart';
// import 'package:hama_work/services/localization.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import '../core/supabase_client.dart';
// import '../services/repository.dart';
// import '../widgets/app_scaffold.dart';
// import '../widgets/common.dart';

// class CleaningScreen extends ConsumerStatefulWidget {
//   const CleaningScreen({super.key});

//   @override
//   ConsumerState<CleaningScreen> createState() => _CleaningScreenState();
// }

// class _CleaningScreenState extends ConsumerState<CleaningScreen>
//     with SingleTickerProviderStateMixin {
//   late final TabController _tabs = TabController(length: 3, vsync: this);
//   bool _canView = false, _canEdit = false, _canManage = false, _checking = true;
//   DateTime _from = DateTime.now().subtract(const Duration(days: 29));
//   DateTime _to = DateTime.now();
//   DateTime _newReportDate = DateTime.now();

//   @override
//   void initState() {
//     super.initState();
//     _loadPermissions();
//   }

//   @override
//   void dispose() {
//     _tabs.dispose();
//     super.dispose();
//   }

//   Future<void> _loadPermissions() async {
//     final repo = ref.read(repoProvider);
//     final values = await Future.wait([
//       repo.hasPermission('cleaning.view'),
//       repo.hasPermission('cleaning.edit_report'),
//       repo.hasPermission('cleaning.manage_items'),
//     ]);
//     if (mounted) {
//       setState(() {
//         _canView = values[0];
//         _canEdit = values[1];
//         _canManage = values[2];
//         _checking = false;
//       });
//     }
//   }

//   Future<List<Map<String, dynamic>>> _reports() async => (await supabase
//           .from('cleaning_reports')
//           .select('id,report_date,status,created_at')
//           .order('report_date', ascending: false)
//           .limit(90))
//       .map((e) => Map<String, dynamic>.from(e))
//       .toList();

//   Future<List<Map<String, dynamic>>> _summary() async => (await supabase
//           .from('cleaning_daily_summary')
//           .select()
//           .gte('report_date', _from.toIso8601String().substring(0, 10))
//           .lte('report_date', _to.toIso8601String().substring(0, 10))
//           .order('report_date'))
//       .map((e) => Map<String, dynamic>.from(e))
//       .toList();

//   Future<void> _selectNewReportDate() async {
//     final selected = await showDatePicker(
//       context: context,
//       initialDate: _newReportDate,
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2100),
//       helpText: 'اختر تاريخ تقرير النظافة',
//       confirmText: 'اعتماد التاريخ',
//       cancelText: 'إلغاء',
//     );
//     if (selected != null && mounted) {
//       setState(() {
//         _newReportDate = DateTime(
//           selected.year,
//           selected.month,
//           selected.day,
//         );
//       });
//     }
//   }

//   Future<void> _createReport() async {
//     try {
//       final reportDate = '${_newReportDate.year.toString().padLeft(4, '0')}-'
//           '${_newReportDate.month.toString().padLeft(2, '0')}-'
//           '${_newReportDate.day.toString().padLeft(2, '0')}';
//       final id = await supabase.rpc(
//         'create_cleaning_report',
//         params: {'p_report_date': reportDate},
//       );
//       if (mounted) context.push('/cleaning/report/$id');
//     } catch (e) {
//       _toast('تعذر إنشاء التقرير: $e');
//     }
//   }

//   Widget _newReportDateSelector() => Padding(
//         padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
//         child: Row(
//           children: [
//             const Icon(Icons.calendar_month_outlined),
//             const SizedBox(width: 8),
//             const Expanded(
//               child: Text(
//                 'تاريخ التقرير الجديد',
//                 style: TextStyle(fontWeight: FontWeight.w600),
//               ),
//             ),
//             OutlinedButton.icon(
//               onPressed: _selectNewReportDate,
//               icon: const Icon(Icons.edit_calendar_outlined),
//               label: Text(_date(_newReportDate)),
//             ),
//           ],
//         ),
//       );

//   void _toast(String s) =>
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

//   @override
//   Widget build(BuildContext context) {
//     if (_checking) {
//       return const AppScaffold(
//         title: 'إدارة النظافة والاستلام',
//         body: Center(child: CircularProgressIndicator()),
//       );
//     }
//     if (!_canView && !_canManage) {
//       return const AppScaffold(
//         title: 'إدارة النظافة والاستلام',
//         body: Center(child: T('ليس لديك صلاحية عرض هذه الشاشة')),
//       );
//     }
//     return AppScaffold(
//       title: 'إدارة النظافة والاستلام',
//       actions: [
//         if (_canManage)
//           IconButton(
//             tooltip: 'تعريف الأماكن والبنود',
//             onPressed: () => context.push('/cleaning/admin'),
//             icon: const Icon(Icons.settings_suggest),
//           )
//       ],
//       body: Column(
//         children: [
//           if (_canEdit) _newReportDateSelector(),
//           Material(
//             color: Theme.of(context).colorScheme.surface,
//             child: TabBar(
//               controller: _tabs,
//               isScrollable: true,
//               tabs: const [
//                 Tab(
//                   text: 'التقارير اليومية',
//                   icon: Icon(Icons.fact_check_outlined),
//                 ),
//                 Tab(
//                   text: 'مؤشرات النظافة',
//                   icon: Icon(Icons.insights),
//                 ),
//                 Tab(
//                   text: 'المشكلات المتكررة',
//                   icon: Icon(Icons.repeat),
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: TabBarView(
//               controller: _tabs,
//               children: [
//                 _reportsTab(),
//                 _analyticsTab(),
//                 _repeatedTab(),
//               ],
//             ),
//           ),
//         ],
//       ),
//       floatingActionButton: _canEdit
//           ? FloatingActionButton.extended(
//               onPressed: _createReport,
//               icon: const Icon(Icons.add),
//               label: const Text('إنشاء تقرير'),
//             )
//           : null,
//     );
//   }

//   Widget _reportsTab() => FutureBuilder<List<Map<String, dynamic>>>(
//         future: _reports(),
//         builder: (c, s) {
//           if (s.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (s.hasError) return Center(child: Text('خطأ: ${s.error}'));
//           final rows = s.data ?? [];
//           if (rows.isEmpty) {
//             return const EmptyView(
//               'لا توجد تقارير نظافة حتى الآن',
//               icon: Icons.fact_check_outlined,
//             );
//           }
//           return ListView.separated(
//             padding: const EdgeInsets.all(14),
//             itemCount: rows.length,
//             separatorBuilder: (_, __) => const SizedBox(height: 8),
//             itemBuilder: (c, i) {
//               final r = rows[i];
//               return Card(
//                 child: ListTile(
//                   leading: const CircleAvatar(
//                     child: Icon(Icons.fact_check_outlined),
//                   ),
//                   title: Text('تقرير ${r['report_date']}'),
//                   subtitle: Text(
//                     r['status'] == 'submitted' ? 'تم الاعتماد' : 'مسودة',
//                   ),
//                   trailing: const Icon(Icons.chevron_right),
//                   onTap: () => context.push('/cleaning/report/${r['id']}'),
//                 ),
//               );
//             },
//           );
//         },
//       );

//   Widget _analyticsTab() => FutureBuilder<List<Map<String, dynamic>>>(
//         future: _summary(),
//         builder: (c, s) {
//           if (s.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (s.hasError) return Center(child: Text('خطأ: ${s.error}'));
//           final rows = s.data ?? [];
//           final checks = rows.fold<int>(
//             0,
//             (a, r) => a + (r['total_checks'] as num? ?? 0).toInt(),
//           );
//           final clean = rows.fold<int>(
//             0,
//             (a, r) => a + (r['clean_checks'] as num? ?? 0).toInt(),
//           );
//           final pct = checks == 0 ? 0.0 : clean * 100 / checks;

//           return ListView(
//             padding: const EdgeInsets.all(16),
//             children: [
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton.icon(
//                       onPressed: () => _pickDate(true),
//                       icon: const Icon(Icons.date_range),
//                       label: Text('من ${_date(_from)}'),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: OutlinedButton.icon(
//                       onPressed: () => _pickDate(false),
//                       icon: const Icon(Icons.event),
//                       label: Text('إلى ${_date(_to)}'),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 14),
//               _metric('نسبة النظافة الإجمالية', pct, Colors.teal),
//               const SizedBox(height: 8),
//               _metric('نسبة عدم المطابقة', 100 - pct, Colors.red),
//               const SizedBox(height: 18),
//               const Text(
//                 'الأداء اليومي',
//                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
//               ),
//               const SizedBox(height: 8),
//               ...rows.map(
//                 (r) => Card(
//                   child: ListTile(
//                     title: Text('${r['report_date']}'),
//                     subtitle: Text(
//                       'خط 1: ${r['line1_percent'] ?? 0}%  •  خط 2: ${r['line2_percent'] ?? 0}%'
//                       '${((r['station_total'] as num?)?.toInt() ?? 0) > 0 ? '  •  المحطة: ${r['station_percent'] ?? 0}%' : ''}',
//                     ),
//                     trailing: Text(
//                       '${r['overall_percent'] ?? 0}%',
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 18,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//               if (rows.isEmpty) const EmptyView('لا توجد تقارير في هذه الفترة'),
//             ],
//           );
//         },
//       );

//   Widget _metric(String title, double value, Color color) => Card(
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(title),
//               const SizedBox(height: 8),
//               Text(
//                 '${value.toStringAsFixed(2)}%',
//                 style: TextStyle(
//                   fontSize: 30,
//                   fontWeight: FontWeight.w900,
//                   color: color,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               LinearProgressIndicator(
//                 value: (value / 100).clamp(0.0, 1.0),
//                 color: color,
//               ),
//             ],
//           ),
//         ),
//       );

//   Widget _repeatedTab() => FutureBuilder<List<Map<String, dynamic>>>(
//         future: supabase
//             .from('cleaning_repeated_items')
//             .select()
//             .order('last_failure_date', ascending: false)
//             .order('failure_count', ascending: false)
//             .limit(100)
//             .then(
//               (v) =>
//                   (v as List).map((e) => Map<String, dynamic>.from(e)).toList(),
//             ),
//         builder: (c, s) {
//           if (s.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (s.hasError) return Center(child: Text('خطأ: ${s.error}'));
//           final rows = s.data ?? [];
//           return ListView(
//             padding: const EdgeInsets.all(14),
//             children: [
//               const Text(
//                 'البنود التي سجلت عدم مطابقة',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 8),
//               ...rows.map(
//                 (r) => Card(
//                   child: ListTile(
//                     onTap: () => _showRepeatedFailureDates(r),
//                     leading: CircleAvatar(
//                       backgroundColor: Colors.red.shade50,
//                       child: Text('${r['failure_count']}'),
//                     ),
//                     title: Text('${r['item_name_snapshot']}'),
//                     subtitle: Text(
//                       '${r['location_name_snapshot']} • ${_scopeLabel(r['line_number'])} • آخر مشكلة: ${r['last_failure_date'] ?? '-'}',
//                     ),
//                     trailing: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text('${r['failure_rate']}%'),
//                         const SizedBox(width: 6),
//                         const Icon(Icons.chevron_right),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//               if (rows.isEmpty)
//                 const EmptyView('لا توجد حالات عدم مطابقة مسجلة'),
//             ],
//           );
//         },
//       );

//   String _scopeLabel(dynamic lineNumber) {
//     final line = (lineNumber as num?)?.toInt() ?? 0;
//     if (line == 0) return 'المحطة بالكامل';
//     return 'خط $line';
//   }

//   Future<void> _showRepeatedFailureDates(
//     Map<String, dynamic> item,
//   ) async {
//     try {
//       var detailsQuery = supabase
//           .from('cleaning_report_details')
//           .select('report_id')
//           .eq('line_number', item['line_number'])
//           .eq('is_clean', false);

//       final itemId = item['item_id'];
//       if (itemId != null) {
//         detailsQuery = detailsQuery.eq('item_id', itemId);
//       } else {
//         detailsQuery = detailsQuery
//             .eq('item_name_snapshot', item['item_name_snapshot'])
//             .eq('location_name_snapshot', item['location_name_snapshot']);
//       }

//       final detailRows = await detailsQuery;
//       final reportIds = (detailRows as List)
//           .map((row) => row['report_id'].toString())
//           .toSet()
//           .toList();

//       if (!mounted) return;

//       if (reportIds.isEmpty) {
//         await showDialog<void>(
//           context: context,
//           builder: (dialogContext) => AlertDialog(
//             title: const Text('تواريخ تكرار المشكلة'),
//             content: const Text('لا توجد تواريخ مسجلة لهذا البند.'),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(dialogContext),
//                 child: const Text('إغلاق'),
//               ),
//             ],
//           ),
//         );
//         return;
//       }

//       final reports = await supabase
//           .from('cleaning_reports')
//           .select('id,report_date')
//           .inFilter('id', reportIds)
//           .order('report_date', ascending: false);

//       if (!mounted) return;

//       final dates = (reports as List)
//           .map((row) => row['report_date'].toString())
//           .toList();

//       await showDialog<void>(
//         context: context,
//         builder: (dialogContext) => AlertDialog(
//           title: const Text('تواريخ تكرار المشكلة'),
//           content: SizedBox(
//             width: double.maxFinite,
//             height: dates.length > 5 ? 360 : dates.length * 52.0 + 110,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   '${item['item_name_snapshot']}',
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   '${item['location_name_snapshot']} • ${_scopeLabel(item['line_number'])}',
//                   style: Theme.of(dialogContext).textTheme.bodySmall,
//                 ),
//                 const SizedBox(height: 12),
//                 Text('عدد مرات عدم المطابقة: ${dates.length}'),
//                 const Divider(),
//                 Flexible(
//                   child: ListView.separated(
//                     shrinkWrap: true,
//                     itemCount: dates.length,
//                     separatorBuilder: (_, __) => const Divider(height: 1),
//                     itemBuilder: (context, index) => ListTile(
//                       dense: true,
//                       leading: CircleAvatar(
//                         radius: 14,
//                         child: Text('${index + 1}'),
//                       ),
//                       title: Text(dates[index]),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(dialogContext),
//               child: const Text('إغلاق'),
//             ),
//           ],
//         ),
//       );
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('تعذر تحميل تواريخ تكرار المشكلة: $e')),
//       );
//     }
//   }

//   Future<void> _pickDate(bool from) async {
//     final v = await showDatePicker(
//       context: context,
//       initialDate: from ? _from : _to,
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2100),
//     );
//     if (v != null) {
//       setState(() => from ? _from = v : _to = v);
//     }
//   }

//   String _date(DateTime d) =>
//       '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
// }

// class CleaningReportScreen extends ConsumerStatefulWidget {
//   final String reportId;
//   const CleaningReportScreen({super.key, required this.reportId});

//   @override
//   ConsumerState<CleaningReportScreen> createState() =>
//       _CleaningReportScreenState();
// }

// class _CleaningReportScreenState extends ConsumerState<CleaningReportScreen> {
//   bool _canEdit = false, _loading = true, _saving = false, _savingDate = false;
//   List<Map<String, dynamic>> _rows = [];
//   final Map<String, bool> _original = {};
//   String _filter = 'all';
//   DateTime? _reportDate;

//   @override
//   void initState() {
//     super.initState();
//     _init();
//   }

//   Future<void> _init() async {
//     _canEdit =
//         await ref.read(repoProvider).hasPermission('cleaning.edit_report');
//     await _load();
//   }

//   Future<void> _load() async {
//     try {
//       final report = await supabase
//           .from('cleaning_reports')
//           .select('id,report_date')
//           .eq('id', widget.reportId)
//           .single();

//       final v = await supabase
//           .from('cleaning_report_details')
//           .select()
//           .eq('report_id', widget.reportId)
//           .order('parent_sort_order_snapshot', ascending: true)
//           .order('location_sort_order_snapshot', ascending: true)
//           .order('item_sort_order_snapshot', ascending: true)
//           .order('line_number', ascending: true);
//       if (mounted) {
//         setState(() {
//           _reportDate = DateTime.parse(report['report_date'].toString());
//           _rows = (v as List).map((e) => Map<String, dynamic>.from(e)).toList();
//           _original
//             ..clear()
//             ..addEntries(
//               _rows.map(
//                 (r) => MapEntry(r['id'].toString(), r['is_clean'] == true),
//               ),
//             );
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('$e')),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }

//   String _formatDate(DateTime date) => '${date.day.toString().padLeft(2, '0')}/'
//       '${date.month.toString().padLeft(2, '0')}/'
//       '${date.year}';

//   String _databaseDate(DateTime date) =>
//       '${date.year.toString().padLeft(4, '0')}-'
//       '${date.month.toString().padLeft(2, '0')}-'
//       '${date.day.toString().padLeft(2, '0')}';

//   Future<void> _changeReportDate() async {
//     if (!_canEdit || _reportDate == null || _savingDate) return;

//     final selected = await showDatePicker(
//       context: context,
//       initialDate: _reportDate!,
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2100),
//       helpText: 'تعديل تاريخ تقرير النظافة',
//       confirmText: 'حفظ التاريخ',
//       cancelText: 'إلغاء',
//     );
//     if (selected == null || !mounted) return;

//     final normalized = DateTime(selected.year, selected.month, selected.day);
//     if (normalized.year == _reportDate!.year &&
//         normalized.month == _reportDate!.month &&
//         normalized.day == _reportDate!.day) {
//       return;
//     }

//     setState(() => _savingDate = true);
//     try {
//       final newDate = _databaseDate(normalized);
//       final duplicate = await supabase
//           .from('cleaning_reports')
//           .select('id')
//           .eq('report_date', newDate)
//           .neq('id', widget.reportId)
//           .maybeSingle();

//       if (duplicate != null) {
//         throw Exception('يوجد تقرير آخر مسجل بهذا التاريخ بالفعل');
//       }

//       await supabase
//           .from('cleaning_reports')
//           .update({'report_date': newDate}).eq('id', widget.reportId);

//       if (mounted) {
//         setState(() => _reportDate = normalized);
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('تم تعديل تاريخ التقرير بنجاح')),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('تعذر تعديل التاريخ: $e')),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _savingDate = false);
//     }
//   }

//   Widget _reportDateHeader() => Card(
//         margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
//         child: ListTile(
//           leading: const Icon(Icons.calendar_month_outlined),
//           title: const Text('تاريخ التقرير'),
//           subtitle: Text(
//             _reportDate == null
//                 ? 'جارٍ تحميل التاريخ...'
//                 : _formatDate(_reportDate!),
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           trailing: _canEdit
//               ? IconButton(
//                   tooltip: 'تعديل تاريخ التقرير',
//                   onPressed: _savingDate ? null : _changeReportDate,
//                   icon: _savingDate
//                       ? const SizedBox(
//                           width: 20,
//                           height: 20,
//                           child: CircularProgressIndicator(strokeWidth: 2),
//                         )
//                       : const Icon(Icons.edit_calendar_outlined),
//                 )
//               : null,
//         ),
//       );

//   Future<void> _toggle(Map<String, dynamic> row, bool value) async {
//     setState(() => row['is_clean'] = value);
//   }

//   Future<void> _save() async {
//     setState(() => _saving = true);
//     try {
//       for (final r in _rows) {
//         final id = r['id'].toString();
//         final v = r['is_clean'] == true;
//         if (_original[id] != v) {
//           await supabase.rpc('update_cleaning_status', params: {
//             'p_detail_id': id,
//             'p_is_clean': v,
//           });
//           _original[id] = v;
//         }
//       }
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('تم حفظ تقرير النظافة بنجاح')),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('تعذر حفظ بعض التعديلات: $e')),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _saving = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Pair line 1 and line 2 for each checklist item. The database query
//     // orders the rows by the stored sort_order snapshot columns.
//     final groups = <String, Map<String, Map<String, Map<String, dynamic>>>>{};

//     for (final row in _rows) {
//       final locationName = (row['location_name_snapshot'] ?? '').toString();
//       final parentName =
//           (row['parent_location_name_snapshot'] ?? locationName).toString();
//       final itemKey = (row['item_id'] ?? row['item_name_snapshot']).toString();

//       final locations = groups.putIfAbsent(
//         parentName,
//         () => <String, Map<String, Map<String, dynamic>>>{},
//       );
//       final items = locations.putIfAbsent(
//         locationName,
//         () => <String, Map<String, dynamic>>{},
//       );
//       final pair = items.putIfAbsent(
//         itemKey,
//         () => <String, dynamic>{
//           'item_name_snapshot': row['item_name_snapshot'],
//           'scope_type': row['scope_type_snapshot'] ?? 'lines',
//           'station': null,
//           'line1': null,
//           'line2': null,
//         },
//       );

//       final lineNumber = (row['line_number'] as num?)?.toInt() ?? 0;
//       if (lineNumber == 0) {
//         pair['station'] = row;
//         pair['scope_type'] = 'station';
//       } else if (lineNumber == 1) {
//         pair['line1'] = row;
//       } else if (lineNumber == 2) {
//         pair['line2'] = row;
//       }
//     }

//     // Keep both line columns visible when filtering by a failed/successful item.
//     final visibleGroups = <String, Map<String, List<Map<String, dynamic>>>>{};
//     for (final parentEntry in groups.entries) {
//       final visibleLocations = <String, List<Map<String, dynamic>>>{};
//       for (final locationEntry in parentEntry.value.entries) {
//         final visibleItems = <Map<String, dynamic>>[];
//         for (final pair in locationEntry.value.values) {
//           final isStation =
//               pair['scope_type'] == 'station' || pair['station'] != null;
//           final station = pair['station'] as Map<String, dynamic>?;
//           final line1 = pair['line1'] as Map<String, dynamic>?;
//           final line2 = pair['line2'] as Map<String, dynamic>?;
//           final stationClean = station?['is_clean'] == true;
//           final line1Clean = line1?['is_clean'] == true;
//           final line2Clean = line2?['is_clean'] == true;

//           final isBad =
//               isStation ? !stationClean : (!line1Clean || !line2Clean);
//           final isGood = isStation ? stationClean : (line1Clean && line2Clean);
//           final show = _filter == 'all' ||
//               (_filter == 'bad' && isBad) ||
//               (_filter == 'good' && isGood);
//           if (show) visibleItems.add(pair);
//         }
//         if (visibleItems.isNotEmpty) {
//           visibleLocations[locationEntry.key] = visibleItems;
//         }
//       }
//       if (visibleLocations.isNotEmpty) {
//         visibleGroups[parentEntry.key] = visibleLocations;
//       }
//     }

//     final total = _rows.length;
//     final good = _rows.where((r) => r['is_clean'] == true).length;
//     final pct = total == 0 ? 0.0 : good * 100 / total;

//     return AppScaffold(
//       title: 'تقرير النظافة اليومي',
//       showBack: true,
//       actions: [
//         if (_canEdit)
//           IconButton(
//             onPressed: _saving ? null : _save,
//             tooltip: 'حفظ التعديلات',
//             icon: _saving
//                 ? const SizedBox(
//                     width: 20,
//                     height: 20,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   )
//                 : const Icon(Icons.save),
//           ),
//       ],
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : Column(
//               children: [
//                 _reportDateHeader(),
//                 Padding(
//                   padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
//                   child: Column(
//                     children: [
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Text(
//                               'نسبة النظافة',
//                               style: Theme.of(context).textTheme.titleMedium,
//                             ),
//                           ),
//                           Text(
//                             '${pct.toStringAsFixed(1)}%',
//                             style: const TextStyle(
//                               fontWeight: FontWeight.w900,
//                               fontSize: 22,
//                               color: Colors.teal,
//                             ),
//                           ),
//                         ],
//                       ),
//                       LinearProgressIndicator(value: pct / 100),
//                       const SizedBox(height: 10),
//                       SegmentedButton<String>(
//                         segments: const [
//                           ButtonSegment(value: 'all', label: Text('الكل')),
//                           ButtonSegment(value: 'bad', label: Text('غير مطابق')),
//                           ButtonSegment(value: 'good', label: Text('مطابق')),
//                         ],
//                         selected: {_filter},
//                         onSelectionChanged: (selection) =>
//                             setState(() => _filter = selection.first),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Expanded(
//                   child: ListView(
//                     padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
//                     children: visibleGroups.entries.map((parentEntry) {
//                       final childLocations = parentEntry.value;
//                       final hasSubLocations = childLocations.keys.any(
//                         (name) => name != parentEntry.key,
//                       );

//                       final firstPair =
//                           childLocations.values.expand((items) => items).first;
//                       final scopeType =
//                           (firstPair['scope_type'] ?? 'lines').toString();

//                       return Card(
//                         child: ExpansionTile(
//                           initiallyExpanded: true,
//                           title: Text(
//                             parentEntry.key,
//                             style: const TextStyle(fontWeight: FontWeight.bold),
//                           ),
//                           children: [
//                             Padding(
//                               padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
//                               child: _tableHeader(scopeType),
//                             ),
//                             ...childLocations.entries.expand((locationEntry) {
//                               final pairs = locationEntry.value;
//                               if (!hasSubLocations ||
//                                   locationEntry.key == parentEntry.key) {
//                                 return pairs.map(
//                                   (pair) => _pairedDetailRow(pair, scopeType),
//                                 );
//                               }

//                               return <Widget>[
//                                 Padding(
//                                   padding: const EdgeInsetsDirectional.only(
//                                     start: 12,
//                                     end: 8,
//                                   ),
//                                   child: ExpansionTile(
//                                     initiallyExpanded: true,
//                                     dense: true,
//                                     title: Text(
//                                       locationEntry.key,
//                                       style: const TextStyle(
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                     children: pairs
//                                         .map((pair) =>
//                                             _pairedDetailRow(pair, scopeType))
//                                         .toList(),
//                                   ),
//                                 ),
//                               ];
//                             }),
//                           ],
//                         ),
//                       );
//                     }).toList(),
//                   ),
//                 ),
//               ],
//             ),
//     );
//   }

//   Widget _tableHeader(String scopeType) => Container(
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//         decoration: BoxDecoration(
//           color: Theme.of(context).colorScheme.surfaceVariant,
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Row(
//           children: [
//             const Expanded(
//               flex: 6,
//               child: Text(
//                 'بيان الفحص',
//                 style: TextStyle(fontWeight: FontWeight.bold),
//               ),
//             ),
//             if (scopeType == 'station')
//               const Expanded(
//                 flex: 2,
//                 child: Center(
//                   child: Text(
//                     'المحطة بالكامل',
//                     style: TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                 ),
//               )
//             else ...[
//               const Expanded(
//                 flex: 2,
//                 child: Center(
//                   child: Text(
//                     'خط 1',
//                     style: TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                 ),
//               ),
//               const Expanded(
//                 flex: 2,
//                 child: Center(
//                   child: Text(
//                     'خط 2',
//                     style: TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                 ),
//               ),
//             ],
//           ],
//         ),
//       );

//   Widget _pairedDetailRow(
//     Map<String, dynamic> pair,
//     String scopeType,
//   ) =>
//       Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
//         child: Row(
//           children: [
//             Expanded(
//               flex: 6,
//               child: Text(
//                 '${pair['item_name_snapshot']}',
//                 style: const TextStyle(fontSize: 13),
//               ),
//             ),
//             if (scopeType == 'station')
//               Expanded(
//                 flex: 2,
//                 child: Center(
//                   child: _lineCheckbox(
//                     pair['station'] as Map<String, dynamic>?,
//                   ),
//                 ),
//               )
//             else ...[
//               Expanded(
//                 flex: 2,
//                 child: Center(
//                   child: _lineCheckbox(pair['line1'] as Map<String, dynamic>?),
//                 ),
//               ),
//               Expanded(
//                 flex: 2,
//                 child: Center(
//                   child: _lineCheckbox(pair['line2'] as Map<String, dynamic>?),
//                 ),
//               ),
//             ],
//           ],
//         ),
//       );

//   Widget _lineCheckbox(Map<String, dynamic>? row) {
//     if (row == null) return const SizedBox.shrink();
//     return Checkbox(
//       value: row['is_clean'] == true,
//       onChanged: _canEdit
//           ? (value) {
//               if (value != null) _toggle(row, value);
//             }
//           : null,
//       activeColor: Colors.teal,
//       visualDensity: VisualDensity.compact,
//       materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//     );
//   }
// }

// class CleaningAdminScreen extends ConsumerStatefulWidget {
//   const CleaningAdminScreen({super.key});

//   @override
//   ConsumerState<CleaningAdminScreen> createState() =>
//       _CleaningAdminScreenState();
// }

// class _CleaningAdminScreenState extends ConsumerState<CleaningAdminScreen> {
//   List<Map<String, dynamic>> _locations = [];
//   String? _selected;
//   String _newLocationScope = 'lines';
//   final _location = TextEditingController();
//   final _item = TextEditingController();
//   bool _loading = true, _allowed = false;

//   @override
//   void initState() {
//     super.initState();
//     _check();
//   }

//   Future<void> _check() async {
//     _allowed =
//         await ref.read(repoProvider).hasPermission('cleaning.manage_items');
//     if (!_allowed) {
//       if (mounted) setState(() => _loading = false);
//       return;
//     }
//     await _load();
//   }

//   @override
//   void dispose() {
//     _location.dispose();
//     _item.dispose();
//     super.dispose();
//   }

//   Future<void> _load() async {
//     final v = await supabase
//         .from('cleaning_locations')
//         .select()
//         .order('sort_order', ascending: true);
//     final fetched =
//         (v as List).map((e) => Map<String, dynamic>.from(e)).toList();

//     int orderOf(Map<String, dynamic> row) =>
//         (row['sort_order'] as num?)?.toInt() ?? 0;

//     int compareOrder(Map<String, dynamic> a, Map<String, dynamic> b) {
//       final byOrder = orderOf(a).compareTo(orderOf(b));
//       if (byOrder != 0) return byOrder;
//       return (a['name'] ?? '').toString().compareTo(
//             (b['name'] ?? '').toString(),
//           );
//     }

//     final roots = fetched.where((e) => e['parent_id'] == null).toList()
//       ..sort(compareOrder);
//     final orderedLocations = <Map<String, dynamic>>[];
//     for (final root in roots) {
//       orderedLocations.add(root);
//       final children = fetched
//           .where((e) => e['parent_id']?.toString() == root['id'].toString())
//           .toList()
//         ..sort(compareOrder);
//       orderedLocations.addAll(children);
//     }
//     // Preserve any orphaned rows instead of silently hiding them.
//     orderedLocations.addAll(
//       fetched.where((e) => !orderedLocations.any(
//             (added) => added['id'].toString() == e['id'].toString(),
//           )),
//     );

//     if (mounted) {
//       setState(() {
//         _locations = orderedLocations;
//         _loading = false;
//         _selected ??=
//             _locations.isEmpty ? null : _locations.first['id'].toString();
//       });
//     }
//   }

//   Future<void> _addLocation() async {
//     if (_location.text.trim().isEmpty) return;

//     final nextOrder = _locations
//             .where((e) => e['parent_id']?.toString() == _selected)
//             .fold<int>(0, (current, e) {
//           final value = (e['sort_order'] as num?)?.toInt() ?? 0;
//           return value > current ? value : current;
//         }) +
//         1;

//     await supabase.from('cleaning_locations').insert({
//       'name': _location.text.trim(),
//       'parent_id': _selected,
//       'sort_order': nextOrder,
//       'scope_type': _selected == null ? _newLocationScope : 'lines',
//     });
//     _location.clear();
//     await _load();
//   }

//   Future<void> _updateMainLocationScope(
//     Map<String, dynamic> location,
//     String scopeType,
//   ) async {
//     try {
//       await supabase
//           .from('cleaning_locations')
//           .update({'scope_type': scopeType}).eq('id', location['id']);
//       await _load();
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('تم تحديث نطاق المكان الرئيسي')),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('تعذر تحديث نطاق المكان: $e')),
//         );
//       }
//     }
//   }

//   Future<void> _addItem() async {
//     if (_item.text.trim().isEmpty || _selected == null) return;
//     final current = _locations.firstWhere(
//       (e) => e['id'].toString() == _selected,
//       orElse: () => {},
//     );
//     if (current.isEmpty) return;

//     final target =
//         current['parent_id'] == null ? _selected : current['id'].toString();
//     final existingItems = await supabase
//         .from('cleaning_items')
//         .select('sort_order')
//         .eq('location_id', target as Object);
//     final nextItemOrder = (existingItems as List).fold<int>(
//           0,
//           (current, item) {
//             final value = (item['sort_order'] as num?)?.toInt() ?? 0;
//             return value > current ? value : current;
//           },
//         ) +
//         1;

//     try {
//       await supabase.from('cleaning_items').insert({
//         'location_id': target,
//         'item_name': _item.text.trim(),
//         'sort_order': nextItemOrder,
//       });
//       _item.clear();
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('تمت إضافة بند الفحص')),
//         );
//       }
//     } on PostgrestException catch (e) {
//       if (!mounted) return;
//       final message = e.code == '23505'
//           ? 'هذا البند موجود بالفعل في هذا المكان'
//           : 'تعذر إضافة البند: ${e.message}';
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(message)),
//       );
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('تعذر إضافة البند: $e')),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AppScaffold(
//       title: 'تعريف الأماكن وبنود الفحص',
//       showBack: true,
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : !_allowed
//               ? const Center(child: T('ليس لديك صلاحية إدارة التعريفات'))
//               : ListView(
//                   padding: const EdgeInsets.all(16),
//                   children: [
//                     const Text(
//                       'إضافة مكان رئيسي أو فرعي',
//                       style:
//                           TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                     ),
//                     TextField(
//                       controller: _location,
//                       decoration: const InputDecoration(
//                         labelText: 'اسم المكان الجديد',
//                       ),
//                     ),
//                     DropdownButtonFormField<String?>(
//                       value: _selected,
//                       decoration: const InputDecoration(
//                         labelText: 'المكان الرئيسي الأب (اختياري)',
//                       ),
//                       items: [
//                         const DropdownMenuItem<String?>(
//                           value: null,
//                           child: Text('مكان رئيسي جديد'),
//                         ),
//                         ..._locations.where((e) => e['parent_id'] == null).map(
//                               (e) => DropdownMenuItem<String?>(
//                                 value: e['id'].toString(),
//                                 child: Text(e['name'].toString()),
//                               ),
//                             ),
//                       ],
//                       onChanged: (v) => setState(() => _selected = v),
//                     ),
//                     if (_selected == null) ...[
//                       const SizedBox(height: 8),
//                       DropdownButtonFormField<String>(
//                         value: _newLocationScope,
//                         decoration: const InputDecoration(
//                           labelText: 'نطاق المكان الرئيسي',
//                         ),
//                         items: const [
//                           DropdownMenuItem(
//                             value: 'lines',
//                             child: Text('مقسم على خط الإنتاج الأول والثاني'),
//                           ),
//                           DropdownMenuItem(
//                             value: 'station',
//                             child: Text('المحطة بالكامل'),
//                           ),
//                         ],
//                         onChanged: (v) {
//                           if (v != null) {
//                             setState(() => _newLocationScope = v);
//                           }
//                         },
//                       ),
//                     ],
//                     const SizedBox(height: 8),
//                     FilledButton.icon(
//                       onPressed: _addLocation,
//                       icon: const Icon(Icons.add_location_alt),
//                       label: const Text('إضافة المكان'),
//                     ),
//                     const Divider(height: 32),
//                     const Text(
//                       'إضافة بند فحص',
//                       style:
//                           TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                     ),
//                     DropdownButtonFormField<String?>(
//                       value: _selected,
//                       decoration: const InputDecoration(
//                         labelText: 'المكان المرتبط بالبند',
//                       ),
//                       items: _locations
//                           .map(
//                             (e) => DropdownMenuItem<String?>(
//                               value: e['id'].toString(),
//                               child: Text(e['name'].toString()),
//                             ),
//                           )
//                           .toList(),
//                       onChanged: (v) => setState(() => _selected = v),
//                     ),
//                     TextField(
//                       controller: _item,
//                       decoration: const InputDecoration(
//                         labelText: 'اسم بند الفحص',
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     FilledButton.icon(
//                       onPressed: _addItem,
//                       icon: const Icon(Icons.add_task),
//                       label: const Text('إضافة البند'),
//                     ),
//                     const Divider(height: 32),
//                     const Text(
//                       'الأماكن المعرفة',
//                       style: TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                     ..._locations.map(
//                       (e) {
//                         final isMain = e['parent_id'] == null;
//                         final scope = (e['scope_type'] ?? 'lines').toString();
//                         return ListTile(
//                           leading: Icon(
//                             isMain
//                                 ? Icons.factory_outlined
//                                 : Icons.subdirectory_arrow_right,
//                           ),
//                           title: Text(e['name'].toString()),
//                           subtitle: Text(
//                             isMain
//                                 ? '${e['is_active'] == true ? 'نشط' : 'موقوف'} • ${scope == 'station' ? 'المحطة بالكامل' : 'خط 1 وخط 2'}'
//                                 : '${e['is_active'] == true ? 'نشط' : 'موقوف'} • يرث نطاق المكان الرئيسي',
//                           ),
//                           trailing: isMain
//                               ? PopupMenuButton<String>(
//                                   tooltip: 'تغيير نطاق المكان',
//                                   onSelected: (value) =>
//                                       _updateMainLocationScope(e, value),
//                                   itemBuilder: (context) => const [
//                                     PopupMenuItem(
//                                       value: 'lines',
//                                       child: Text('خط الإنتاج الأول والثاني'),
//                                     ),
//                                     PopupMenuItem(
//                                       value: 'station',
//                                       child: Text('المحطة بالكامل'),
//                                     ),
//                                   ],
//                                   icon: const Icon(Icons.tune),
//                                 )
//                               : null,
//                         );
//                       },
//                     ),
//                   ],
//                 ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hama_work/providers/providers.dart';
import 'package:hama_work/services/localization.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_client.dart';
import '../services/repository.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/common.dart';

class CleaningScreen extends ConsumerStatefulWidget {
  const CleaningScreen({super.key});

  @override
  ConsumerState<CleaningScreen> createState() => _CleaningScreenState();
}

class _CleaningScreenState extends ConsumerState<CleaningScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  bool _canView = false, _canEdit = false, _canManage = false, _checking = true;
  DateTime _from = DateTime.now().subtract(const Duration(days: 29));
  DateTime _to = DateTime.now();
  DateTime _newReportDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    final repo = ref.read(repoProvider);
    final values = await Future.wait([
      repo.hasPermission('cleaning.view'),
      repo.hasPermission('cleaning.edit_report'),
      repo.hasPermission('cleaning.manage_items'),
    ]);
    if (mounted) {
      setState(() {
        _canView = values[0];
        _canEdit = values[1];
        _canManage = values[2];
        _checking = false;
      });
    }
  }

  Future<List<Map<String, dynamic>>> _reports() async =>
      (await supabase
              .from('cleaning_reports')
              .select('id,report_date,status,created_at')
              .order('report_date', ascending: false)
              .limit(90))
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

  Future<List<Map<String, dynamic>>> _summary() async =>
      (await supabase
              .from('cleaning_daily_summary')
              .select()
              .gte('report_date', _from.toIso8601String().substring(0, 10))
              .lte('report_date', _to.toIso8601String().substring(0, 10))
              .order('report_date'))
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

  Future<void> _selectNewReportDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _newReportDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'اختر تاريخ تقرير النظافة',
      confirmText: 'اعتماد التاريخ',
      cancelText: 'إلغاء',
    );
    if (selected != null && mounted) {
      setState(() {
        _newReportDate = DateTime(
          selected.year,
          selected.month,
          selected.day,
        );
      });
    }
  }

  Future<void> _createReport() async {
    try {
      final reportDate =
          '${_newReportDate.year.toString().padLeft(4, '0')}-'
          '${_newReportDate.month.toString().padLeft(2, '0')}-'
          '${_newReportDate.day.toString().padLeft(2, '0')}';
      final id = await supabase.rpc(
        'create_cleaning_report',
        params: {'p_report_date': reportDate},
      );
      if (mounted) context.push('/cleaning/report/$id');
    } catch (e) {
      _toast('تعذر إنشاء التقرير: $e');
    }
  }

  Widget _newReportDateSelector() => Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
        child: Row(
          children: [
            const Icon(Icons.calendar_month_outlined),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'تاريخ التقرير الجديد',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            OutlinedButton.icon(
              onPressed: _selectNewReportDate,
              icon: const Icon(Icons.edit_calendar_outlined),
              label: Text(_date(_newReportDate)),
            ),
          ],
        ),
      );

  void _toast(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const AppScaffold(
        title: 'إدارة النظافة والاستلام',
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!_canView && !_canManage) {
      return const AppScaffold(
        title: 'إدارة النظافة والاستلام',
        body: Center(child: T('ليس لديك صلاحية عرض هذه الشاشة')),
      );
    }
    return AppScaffold(
      title: 'إدارة النظافة والاستلام',
      actions: [
        if (_canManage)
          IconButton(
            tooltip: 'تعريف الأماكن والبنود',
            onPressed: () => context.push('/cleaning/admin'),
            icon: const Icon(Icons.settings_suggest),
          )
      ],
      body: Column(
        children: [
          if (_canEdit) _newReportDateSelector(),
          Material(
            color: Theme.of(context).colorScheme.surface,
            child: TabBar(
              controller: _tabs,
              isScrollable: true,
              tabs: const [
                Tab(
                  text: 'التقارير اليومية',
                  icon: Icon(Icons.fact_check_outlined),
                ),
                Tab(
                  text: 'مؤشرات النظافة',
                  icon: Icon(Icons.insights),
                ),
                Tab(
                  text: 'المشكلات المتكررة',
                  icon: Icon(Icons.repeat),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _reportsTab(),
                _analyticsTab(),
                _repeatedTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _canEdit
          ? FloatingActionButton.extended(
              onPressed: _createReport,
              icon: const Icon(Icons.add),
              label: const Text('إنشاء تقرير'),
            )
          : null,
    );
  }

  Widget _reportsTab() => FutureBuilder<List<Map<String, dynamic>>>(
        future: _reports(),
        builder: (c, s) {
          if (s.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) return Center(child: Text('خطأ: ${s.error}'));
          final rows = s.data ?? [];
          if (rows.isEmpty) {
            return const EmptyView(
              'لا توجد تقارير نظافة حتى الآن',
              icon: Icons.fact_check_outlined,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(14),
            itemCount: rows.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (c, i) {
              final r = rows[i];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.fact_check_outlined),
                  ),
                  title: Text('تقرير ${r['report_date']}'),
                  subtitle: Text(
                    r['status'] == 'submitted' ? 'تم الاعتماد' : 'مسودة',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/cleaning/report/${r['id']}'),
                ),
              );
            },
          );
        },
      );

  Widget _analyticsTab() => FutureBuilder<List<Map<String, dynamic>>>(
        future: _summary(),
        builder: (c, s) {
          if (s.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) return Center(child: Text('خطأ: ${s.error}'));
          final rows = s.data ?? [];
          final checks = rows.fold<int>(
            0,
            (a, r) => a + (r['total_checks'] as num? ?? 0).toInt(),
          );
          final clean = rows.fold<int>(
            0,
            (a, r) => a + (r['clean_checks'] as num? ?? 0).toInt(),
          );
          final pct = checks == 0 ? 0.0 : clean * 100 / checks;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(true),
                      icon: const Icon(Icons.date_range),
                      label: Text('من ${_date(_from)}'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(false),
                      icon: const Icon(Icons.event),
                      label: Text('إلى ${_date(_to)}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _metric('نسبة النظافة الإجمالية', pct, Colors.teal),
              const SizedBox(height: 8),
              _metric('نسبة عدم المطابقة', 100 - pct, Colors.red),
              const SizedBox(height: 18),
              const Text(
                'الأداء اليومي',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 8),
              ...rows.map(
                (r) => Card(
                  child: ListTile(
                    title: Text('${r['report_date']}'),
                    subtitle: Text(
                      'خط 1: ${r['line1_percent'] ?? 0}%  •  خط 2: ${r['line2_percent'] ?? 0}%'
                      '${((r['station_total'] as num?)?.toInt() ?? 0) > 0 ? '  •  المحطة: ${r['station_percent'] ?? 0}%' : ''}',
                    ),
                    trailing: Text(
                      '${r['overall_percent'] ?? 0}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ),
              if (rows.isEmpty)
                const EmptyView('لا توجد تقارير في هذه الفترة'),
            ],
          );
        },
      );

  Widget _metric(String title, double value, Color color) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title),
              const SizedBox(height: 8),
              Text(
                '${value.toStringAsFixed(2)}%',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (value / 100).clamp(0.0, 1.0),
                color: color,
              ),
            ],
          ),
        ),
      );

  Widget _repeatedTab() => FutureBuilder<List<Map<String, dynamic>>>(
        future: supabase
            .from('cleaning_repeated_items')
            .select()
            .order('last_failure_date', ascending: false)
            .order('failure_count', ascending: false)
            .limit(100)
            .then(
              (v) => (v as List)
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList(),
            ),
        builder: (c, s) {
          if (s.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) return Center(child: Text('خطأ: ${s.error}'));
          final rows = s.data ?? [];
          return ListView(
            padding: const EdgeInsets.all(14),
            children: [
              const Text(
                'البنود التي سجلت عدم مطابقة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...rows.map(
                (r) => Card(
                  child: ListTile(
                    onTap: () => _showRepeatedFailureDates(r),
                    leading: CircleAvatar(
                      backgroundColor: Colors.red.shade50,
                      child: Text('${r['failure_count']}'),
                    ),
                    title: Text('${r['item_name_snapshot']}'),
                    subtitle: Text(
                      '${r['location_name_snapshot']} • ${_scopeLabel(r['line_number'])} • آخر مشكلة: ${r['last_failure_date'] ?? '-'}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${r['failure_rate']}%'),
                        const SizedBox(width: 6),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              ),
              if (rows.isEmpty)
                const EmptyView('لا توجد حالات عدم مطابقة مسجلة'),
            ],
          );
        },
      );

  String _scopeLabel(dynamic lineNumber) {
    final line = (lineNumber as num?)?.toInt() ?? 0;
    if (line == 0) return 'المحطة بالكامل';
    return 'خط $line';
  }

  Future<void> _showRepeatedFailureDates(
    Map<String, dynamic> item,
  ) async {
    try {
      var detailsQuery = supabase
          .from('cleaning_report_details')
          .select('report_id')
          .eq('line_number', item['line_number'])
          .eq('is_clean', false);

      final itemId = item['item_id'];
      if (itemId != null) {
        detailsQuery = detailsQuery.eq('item_id', itemId);
      } else {
        detailsQuery = detailsQuery
            .eq('item_name_snapshot', item['item_name_snapshot'])
            .eq('location_name_snapshot', item['location_name_snapshot']);
      }

      final detailRows = await detailsQuery;
      final reportIds = (detailRows as List)
          .map((row) => row['report_id'].toString())
          .toSet()
          .toList();

      if (!mounted) return;

      if (reportIds.isEmpty) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('تواريخ تكرار المشكلة'),
            content: const Text('لا توجد تواريخ مسجلة لهذا البند.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إغلاق'),
              ),
            ],
          ),
        );
        return;
      }

      final reports = await supabase
          .from('cleaning_reports')
          .select('id,report_date')
          .inFilter('id', reportIds)
          .order('report_date', ascending: false);

      if (!mounted) return;

      final dates = (reports as List)
          .map((row) => row['report_date'].toString())
          .toList();

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('تواريخ تكرار المشكلة'),
          content: SizedBox(
            width: double.maxFinite,
            height: dates.length > 5 ? 360 : dates.length * 52.0 + 110,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item['item_name_snapshot']}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item['location_name_snapshot']} • ${_scopeLabel(item['line_number'])}',
                  style: Theme.of(dialogContext).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Text('عدد مرات عدم المطابقة: ${dates.length}'),
                const Divider(),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: dates.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) => ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 14,
                        child: Text('${index + 1}'),
                      ),
                      title: Text(dates[index]),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إغلاق'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تحميل تواريخ تكرار المشكلة: $e')),
      );
    }
  }

  Future<void> _pickDate(bool from) async {
    final v = await showDatePicker(
      context: context,
      initialDate: from ? _from : _to,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (v != null) {
      setState(() => from ? _from = v : _to = v);
    }
  }

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class CleaningReportScreen extends ConsumerStatefulWidget {
  final String reportId;
  const CleaningReportScreen({super.key, required this.reportId});

  @override
  ConsumerState<CleaningReportScreen> createState() =>
      _CleaningReportScreenState();
}

class _CleaningReportScreenState extends ConsumerState<CleaningReportScreen> {
  bool _canEdit = false, _loading = true, _saving = false, _savingDate = false;
  List<Map<String, dynamic>> _rows = [];
  final Map<String, bool> _original = {};
  String _filter = 'all';
  DateTime? _reportDate;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _canEdit =
        await ref.read(repoProvider).hasPermission('cleaning.edit_report');
    await _load();
  }

  Future<void> _load() async {
    try {
      final report = await supabase
          .from('cleaning_reports')
          .select('id,report_date')
          .eq('id', widget.reportId)
          .single();

      final v = await supabase
          .from('cleaning_report_details')
          .select()
          .eq('report_id', widget.reportId)
          .order('parent_sort_order_snapshot', ascending: true)
          .order('location_sort_order_snapshot', ascending: true)
          .order('item_sort_order_snapshot', ascending: true)
          .order('line_number', ascending: true);
      if (mounted) {
        setState(() {
          _reportDate = DateTime.parse(report['report_date'].toString());
          _rows = (v as List).map((e) => Map<String, dynamic>.from(e)).toList();
          _original
            ..clear()
            ..addEntries(
              _rows.map(
                (r) => MapEntry(r['id'].toString(), r['is_clean'] == true),
              ),
            );
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';

  String _databaseDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Future<void> _changeReportDate() async {
    if (!_canEdit || _reportDate == null || _savingDate) return;

    final selected = await showDatePicker(
      context: context,
      initialDate: _reportDate!,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'تعديل تاريخ تقرير النظافة',
      confirmText: 'حفظ التاريخ',
      cancelText: 'إلغاء',
    );
    if (selected == null || !mounted) return;

    final normalized = DateTime(selected.year, selected.month, selected.day);
    if (normalized.year == _reportDate!.year &&
        normalized.month == _reportDate!.month &&
        normalized.day == _reportDate!.day) {
      return;
    }

    setState(() => _savingDate = true);
    try {
      final newDate = _databaseDate(normalized);
      final duplicate = await supabase
          .from('cleaning_reports')
          .select('id')
          .eq('report_date', newDate)
          .neq('id', widget.reportId)
          .maybeSingle();

      if (duplicate != null) {
        throw Exception('يوجد تقرير آخر مسجل بهذا التاريخ بالفعل');
      }

      await supabase
          .from('cleaning_reports')
          .update({'report_date': newDate})
          .eq('id', widget.reportId);

      if (mounted) {
        setState(() => _reportDate = normalized);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تعديل تاريخ التقرير بنجاح')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تعديل التاريخ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingDate = false);
    }
  }

  Widget _reportDateHeader() => Card(
        margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
        child: ListTile(
          leading: const Icon(Icons.calendar_month_outlined),
          title: const Text('تاريخ التقرير'),
          subtitle: Text(
            _reportDate == null
                ? 'جارٍ تحميل التاريخ...'
                : _formatDate(_reportDate!),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          trailing: _canEdit
              ? IconButton(
                  tooltip: 'تعديل تاريخ التقرير',
                  onPressed: _savingDate ? null : _changeReportDate,
                  icon: _savingDate
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.edit_calendar_outlined),
                )
              : null,
        ),
      );

  Future<void> _toggle(Map<String, dynamic> row, bool value) async {
    setState(() => row['is_clean'] = value);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      for (final r in _rows) {
        final id = r['id'].toString();
        final v = r['is_clean'] == true;
        if (_original[id] != v) {
          await supabase.rpc('update_cleaning_status', params: {
            'p_detail_id': id,
            'p_is_clean': v,
          });
          _original[id] = v;
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ تقرير النظافة بنجاح')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر حفظ بعض التعديلات: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Pair line 1 and line 2 for each checklist item. The database query
    // orders the rows by the stored sort_order snapshot columns.
    final groups =
        <String, Map<String, Map<String, Map<String, dynamic>>>>{};

    for (final row in _rows) {
      final locationName = (row['location_name_snapshot'] ?? '').toString();
      final parentName =
          (row['parent_location_name_snapshot'] ?? locationName).toString();
      final itemKey = (row['item_id'] ?? row['item_name_snapshot']).toString();

      final locations = groups.putIfAbsent(
        parentName,
        () => <String, Map<String, Map<String, dynamic>>>{},
      );
      final items = locations.putIfAbsent(
        locationName,
        () => <String, Map<String, dynamic>>{},
      );
      final pair = items.putIfAbsent(
        itemKey,
        () => <String, dynamic>{
          'item_name_snapshot': row['item_name_snapshot'],
          'scope_type': row['scope_type_snapshot'] ?? 'lines',
          'station': null,
          'line1': null,
          'line2': null,
        },
      );

      final lineNumber = (row['line_number'] as num?)?.toInt() ?? 0;
      if (lineNumber == 0) {
        pair['station'] = row;
        pair['scope_type'] = 'station';
      } else if (lineNumber == 1) {
        pair['line1'] = row;
      } else if (lineNumber == 2) {
        pair['line2'] = row;
      }
    }

    // Keep both line columns visible when filtering by a failed/successful item.
    final visibleGroups =
        <String, Map<String, List<Map<String, dynamic>>>>{};
    for (final parentEntry in groups.entries) {
      final visibleLocations = <String, List<Map<String, dynamic>>>{};
      for (final locationEntry in parentEntry.value.entries) {
        final visibleItems = <Map<String, dynamic>>[];
        for (final pair in locationEntry.value.values) {
          final isStation = pair['scope_type'] == 'station' ||
              pair['station'] != null;
          final station = pair['station'] as Map<String, dynamic>?;
          final line1 = pair['line1'] as Map<String, dynamic>?;
          final line2 = pair['line2'] as Map<String, dynamic>?;
          final stationClean = station?['is_clean'] == true;
          final line1Clean = line1?['is_clean'] == true;
          final line2Clean = line2?['is_clean'] == true;

          final isBad = isStation
              ? !stationClean
              : (!line1Clean || !line2Clean);
          final isGood = isStation
              ? stationClean
              : (line1Clean && line2Clean);
          final show = _filter == 'all' ||
              (_filter == 'bad' && isBad) ||
              (_filter == 'good' && isGood);
          if (show) visibleItems.add(pair);
        }
        if (visibleItems.isNotEmpty) {
          visibleLocations[locationEntry.key] = visibleItems;
        }
      }
      if (visibleLocations.isNotEmpty) {
        visibleGroups[parentEntry.key] = visibleLocations;
      }
    }

    final total = _rows.length;
    final good = _rows.where((r) => r['is_clean'] == true).length;
    final pct = total == 0 ? 0.0 : good * 100 / total;

    return AppScaffold(
      title: 'تقرير النظافة اليومي',
      showBack: true,
      actions: [
        if (_canEdit)
          IconButton(
            onPressed: _saving ? null : _save,
            tooltip: 'حفظ التعديلات',
            icon: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
          ),
      ],
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _reportDateHeader(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'نسبة النظافة',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            '${pct.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 22,
                              color: Colors.teal,
                            ),
                          ),
                        ],
                      ),
                      LinearProgressIndicator(value: pct / 100),
                      const SizedBox(height: 10),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'all', label: Text('الكل')),
                          ButtonSegment(value: 'bad', label: Text('غير مطابق')),
                          ButtonSegment(value: 'good', label: Text('مطابق')),
                        ],
                        selected: {_filter},
                        onSelectionChanged: (selection) =>
                            setState(() => _filter = selection.first),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                    children: visibleGroups.entries.map((parentEntry) {
                      final childLocations = parentEntry.value;
                      final hasSubLocations = childLocations.keys.any(
                        (name) => name != parentEntry.key,
                      );

                      final firstPair = childLocations.values
                          .expand((items) => items)
                          .first;
                      final scopeType =
                          (firstPair['scope_type'] ?? 'lines').toString();

                      return Card(
                        child: ExpansionTile(
                          initiallyExpanded: true,
                          title: Text(
                            parentEntry.key,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                              child: _tableHeader(scopeType),
                            ),
                            ...childLocations.entries.expand((locationEntry) {
                              final pairs = locationEntry.value;
                              if (!hasSubLocations ||
                                  locationEntry.key == parentEntry.key) {
                                return pairs.map(
                                  (pair) => _pairedDetailRow(pair, scopeType),
                                );
                              }

                              return <Widget>[
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 12,
                                    end: 8,
                                  ),
                                  child: ExpansionTile(
                                    initiallyExpanded: true,
                                    dense: true,
                                    title: Text(
                                      locationEntry.key,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    children: pairs
                                        .map((pair) =>
                                            _pairedDetailRow(pair, scopeType))
                                        .toList(),
                                  ),
                                ),
                              ];
                            }),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _tableHeader(String scopeType) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Expanded(
              flex: 6,
              child: Text(
                'بيان الفحص',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            if (scopeType == 'station')
              const Expanded(
                flex: 2,
                child: Center(
                  child: Text(
                    'المحطة بالكامل',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              )
            else ...[
              const Expanded(
                flex: 2,
                child: Center(
                  child: Text(
                    'خط 1',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const Expanded(
                flex: 2,
                child: Center(
                  child: Text(
                    'خط 2',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ],
        ),
      );

  Widget _pairedDetailRow(
    Map<String, dynamic> pair,
    String scopeType,
  ) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Row(
          children: [
            Expanded(
              flex: 6,
              child: Text(
                '${pair['item_name_snapshot']}',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            if (scopeType == 'station')
              Expanded(
                flex: 2,
                child: Center(
                  child: _lineCheckbox(
                    pair['station'] as Map<String, dynamic>?,
                  ),
                ),
              )
            else ...[
              Expanded(
                flex: 2,
                child: Center(
                  child: _lineCheckbox(pair['line1'] as Map<String, dynamic>?),
                ),
              ),
              Expanded(
                flex: 2,
                child: Center(
                  child: _lineCheckbox(pair['line2'] as Map<String, dynamic>?),
                ),
              ),
            ],
          ],
        ),
      );

  Widget _lineCheckbox(Map<String, dynamic>? row) {
    if (row == null) return const SizedBox.shrink();
    return Checkbox(
      value: row['is_clean'] == true,
      onChanged: _canEdit
          ? (value) {
              if (value != null) _toggle(row, value);
            }
          : null,
      activeColor: Colors.teal,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

}

class CleaningAdminScreen extends ConsumerStatefulWidget {
  const CleaningAdminScreen({super.key});

  @override
  ConsumerState<CleaningAdminScreen> createState() =>
      _CleaningAdminScreenState();
}

class _CleaningAdminScreenState extends ConsumerState<CleaningAdminScreen> {
  List<Map<String, dynamic>> _locations = [];
  String? _selected;
  String _newLocationScope = 'lines';
  final _location = TextEditingController();
  final _item = TextEditingController();
  bool _loading = true, _allowed = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    _allowed =
        await ref.read(repoProvider).hasPermission('cleaning.manage_items');
    if (!_allowed) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    await _load();
  }

  @override
  void dispose() {
    _location.dispose();
    _item.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final v = await supabase
        .from('cleaning_locations')
        .select()
        .order('sort_order', ascending: true);
    final fetched = (v as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    int orderOf(Map<String, dynamic> row) =>
        (row['sort_order'] as num?)?.toInt() ?? 0;

    int compareOrder(Map<String, dynamic> a, Map<String, dynamic> b) {
      final byOrder = orderOf(a).compareTo(orderOf(b));
      if (byOrder != 0) return byOrder;
      return (a['name'] ?? '').toString().compareTo(
            (b['name'] ?? '').toString(),
          );
    }

    final roots = fetched.where((e) => e['parent_id'] == null).toList()
      ..sort(compareOrder);
    final orderedLocations = <Map<String, dynamic>>[];
    for (final root in roots) {
      orderedLocations.add(root);
      final children = fetched
          .where((e) => e['parent_id']?.toString() == root['id'].toString())
          .toList()
        ..sort(compareOrder);
      orderedLocations.addAll(children);
    }
    // Preserve any orphaned rows instead of silently hiding them.
    orderedLocations.addAll(
      fetched.where((e) => !orderedLocations.any(
            (added) => added['id'].toString() == e['id'].toString(),
          )),
    );

    if (mounted) {
      setState(() {
        _locations = orderedLocations;
        _loading = false;
        _selected ??= _locations.isEmpty
            ? null
            : _locations.first['id'].toString();
      });
    }
  }

  Future<void> _addLocation() async {
    if (_location.text.trim().isEmpty) return;

    final nextOrder = _locations
            .where((e) => e['parent_id']?.toString() == _selected)
            .fold<int>(0, (current, e) {
              final value = (e['sort_order'] as num?)?.toInt() ?? 0;
              return value > current ? value : current;
            }) +
        1;

    await supabase.from('cleaning_locations').insert({
      'name': _location.text.trim(),
      'parent_id': _selected,
      'sort_order': nextOrder,
      'scope_type': _selected == null ? _newLocationScope : 'lines',
    });
    _location.clear();
    await _load();
  }

  Future<void> _updateMainLocationScope(
    Map<String, dynamic> location,
    String scopeType,
  ) async {
    try {
      final currentScope = (location['scope_type'] ?? 'lines').toString();
      if (currentScope == scopeType) return;

      // The database function migrates every historical report atomically.
      await supabase.rpc('change_cleaning_location_scope', params: {
        'p_location_id': location['id'],
        'p_scope_type': scopeType,
      });
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تغيير النطاق وتحديث جميع التقارير القديمة'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تحديث نطاق المكان: $e')),
        );
      }
    }
  }

  Future<void> _addItem() async {
    if (_item.text.trim().isEmpty || _selected == null) return;
    final current = _locations.firstWhere(
      (e) => e['id'].toString() == _selected,
      orElse: () => {},
    );
    if (current.isEmpty) return;

    final target = current['parent_id'] == null
        ? _selected
        : current['id'].toString();
    final existingItems = await supabase
        .from('cleaning_items')
        .select('sort_order')
        .eq('location_id', target as Object);
    final nextItemOrder = (existingItems as List).fold<int>(
          0,
          (current, item) {
            final value = (item['sort_order'] as num?)?.toInt() ?? 0;
            return value > current ? value : current;
          },
        ) +
        1;

    try {
      await supabase.from('cleaning_items').insert({
        'location_id': target,
        'item_name': _item.text.trim(),
        'sort_order': nextItemOrder,
      });
      _item.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تمت إضافة بند الفحص')),
        );
      }
    } on PostgrestException catch (e) {
      if (!mounted) return;
      final message = e.code == '23505'
          ? 'هذا البند موجود بالفعل في هذا المكان'
          : 'تعذر إضافة البند: ${e.message}';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر إضافة البند: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'تعريف الأماكن وبنود الفحص',
      showBack: true,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : !_allowed
              ? const Center(child: T('ليس لديك صلاحية إدارة التعريفات'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      'إضافة مكان رئيسي أو فرعي',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    TextField(
                      controller: _location,
                      decoration: const InputDecoration(
                        labelText: 'اسم المكان الجديد',
                      ),
                    ),
                    DropdownButtonFormField<String?>(
                      value: _selected,
                      decoration: const InputDecoration(
                        labelText: 'المكان الرئيسي الأب (اختياري)',
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('مكان رئيسي جديد'),
                        ),
                        ..._locations
                            .where((e) => e['parent_id'] == null)
                            .map(
                              (e) => DropdownMenuItem<String?>(
                                value: e['id'].toString(),
                                child: Text(e['name'].toString()),
                              ),
                            ),
                      ],
                      onChanged: (v) => setState(() => _selected = v),
                    ),
                    if (_selected == null) ...[
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _newLocationScope,
                        decoration: const InputDecoration(
                          labelText: 'نطاق المكان الرئيسي',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'lines',
                            child: Text('مقسم على خط الإنتاج الأول والثاني'),
                          ),
                          DropdownMenuItem(
                            value: 'station',
                            child: Text('المحطة بالكامل'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _newLocationScope = v);
                          }
                        },
                      ),
                    ],
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: _addLocation,
                      icon: const Icon(Icons.add_location_alt),
                      label: const Text('إضافة المكان'),
                    ),
                    const Divider(height: 32),
                    const Text(
                      'إضافة بند فحص',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    DropdownButtonFormField<String?>(
                      value: _selected,
                      decoration: const InputDecoration(
                        labelText: 'المكان المرتبط بالبند',
                      ),
                      items: _locations
                          .map(
                            (e) => DropdownMenuItem<String?>(
                              value: e['id'].toString(),
                              child: Text(e['name'].toString()),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selected = v),
                    ),
                    TextField(
                      controller: _item,
                      decoration: const InputDecoration(
                        labelText: 'اسم بند الفحص',
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: _addItem,
                      icon: const Icon(Icons.add_task),
                      label: const Text('إضافة البند'),
                    ),
                    const Divider(height: 32),
                    const Text(
                      'الأماكن المعرفة',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    ..._locations.map(
                      (e) {
                        final isMain = e['parent_id'] == null;
                        final scope = (e['scope_type'] ?? 'lines').toString();
                        return ListTile(
                          leading: Icon(
                            isMain
                                ? Icons.factory_outlined
                                : Icons.subdirectory_arrow_right,
                          ),
                          title: Text(e['name'].toString()),
                          subtitle: Text(
                            isMain
                                ? '${e['is_active'] == true ? 'نشط' : 'موقوف'} • ${scope == 'station' ? 'المحطة بالكامل' : 'خط 1 وخط 2'}'
                                : '${e['is_active'] == true ? 'نشط' : 'موقوف'} • يرث نطاق المكان الرئيسي',
                          ),
                          trailing: isMain
                              ? PopupMenuButton<String>(
                                  tooltip: 'تغيير نطاق المكان',
                                  onSelected: (value) =>
                                      _updateMainLocationScope(e, value),
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'lines',
                                      child: Text('خط الإنتاج الأول والثاني'),
                                    ),
                                    PopupMenuItem(
                                      value: 'station',
                                      child: Text('المحطة بالكامل'),
                                    ),
                                  ],
                                  icon: const Icon(Icons.tune),
                                )
                              : null,
                        );
                      },
                    ),
                  ],
                ),
    );
  }
}
