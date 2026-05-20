import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/media_provider.dart';

class DateFilterSheet extends ConsumerStatefulWidget {
  const DateFilterSheet({super.key});

  @override
  ConsumerState<DateFilterSheet> createState() => _DateFilterSheetState();
}

class _DateFilterSheetState extends ConsumerState<DateFilterSheet> {
  DateTime? _startDate;
  DateTime? _endDate;
  bool _enableFilter = false;

  static const _presets = [
    ('Dzisiaj', Duration(days: 0)),
    ('Ostatnie 7 dni', Duration(days: 7)),
    ('Ostatnie 30 dni', Duration(days: 30)),
    ('Ostatnie 3 miesiące', Duration(days: 90)),
    ('Ostatni rok', Duration(days: 365)),
  ];

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd.MM.yyyy');
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurfaceVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text('Filtruj według daty', style: theme.textTheme.titleLarge),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _startDate = null;
                        _endDate = null;
                        _enableFilter = false;
                      });
                      ref.read(mediaProvider.notifier).clearDateFilter();
                      Navigator.pop(context);
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  SwitchListTile(
                    title: const Text('Filtruj zakres dat'),
                    subtitle: const Text('Pokaż tylko media z wybranego okresu'),
                    value: _enableFilter,
                    onChanged: (val) {
                      setState(() => _enableFilter = val);
                      if (!val) {
                        _startDate = null;
                        _endDate = null;
                        ref.read(mediaProvider.notifier).clearDateFilter();
                      }
                    },
                  ),
                  if (_enableFilter) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Szybki wybór',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _presets.map((preset) {
                        final label = preset.$1;
                        final duration = preset.$2;
                        final now = DateTime.now();
                        final expectedStart = DateTime(
                          now.year, now.month, now.day - duration.inDays,
                        );
                        final isSelected = _startDate != null &&
                            _startDate!.isAtSameMomentAs(expectedStart);
                        return FilterChip(
                          label: Text(label),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              _startDate = DateTime(
                                now.year, now.month, now.day - duration.inDays,
                              );
                              _endDate = DateTime(
                                now.year, now.month, now.day, 23, 59, 59,
                              );
                            });
                            _applyFilter();
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Zakres ręczny',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.calendar_today_rounded,
                          color: _startDate != null ? theme.colorScheme.primary : null,
                        ),
                        title: Text(
                          _startDate != null
                              ? 'Od: ${dateFormat.format(_startDate!)}'
                              : 'Wybierz datę początkową',
                        ),
                        trailing: _startDate != null
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  setState(() => _startDate = null);
                                  if (_endDate == null) {
                                    ref.read(mediaProvider.notifier).clearDateFilter();
                                  } else {
                                    _applyFilter();
                                  }
                                },
                              )
                            : null,
                        onTap: () => _pickDate(true),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.calendar_today_rounded,
                          color: _endDate != null ? theme.colorScheme.primary : null,
                        ),
                        title: Text(
                          _endDate != null
                              ? 'Do: ${dateFormat.format(_endDate!)}'
                              : 'Wybierz datę końcową',
                        ),
                        trailing: _endDate != null
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  setState(() => _endDate = null);
                                  if (_startDate == null) {
                                    ref.read(mediaProvider.notifier).clearDateFilter();
                                  } else {
                                    _applyFilter();
                                  }
                                },
                              )
                            : null,
                        onTap: () => _pickDate(false),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_startDate != null || _endDate != null)
                      Card(
                        color: theme.colorScheme.primaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline_rounded, size: 18,
                                  color: theme.colorScheme.onPrimaryContainer),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _buildRangeSummary(dateFormat),
                                  style: TextStyle(
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: (_startDate != null || _endDate != null)
                          ? _applyFilter
                          : null,
                      icon: const Icon(Icons.filter_alt_rounded),
                      label: const Text('Zastosuj filtr'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _buildRangeSummary(DateFormat df) {
    if (_startDate != null && _endDate != null) {
      return 'Pokazuję media od ${df.format(_startDate!)} do ${df.format(_endDate!)}';
    } else if (_startDate != null) {
      return 'Pokazuję media od ${df.format(_startDate!)}';
    } else {
      return 'Pokazuję media do ${df.format(_endDate!)}';
    }
  }

  Future<void> _pickDate(bool isStart) async {
    final now = DateTime.now();
    final initial = isStart ? (_startDate ?? DateTime(now.year - 1)) : (_endDate ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2010),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = DateTime(picked.year, picked.month, picked.day);
        } else {
          _endDate = DateTime(picked.year, picked.month, picked.day, 23, 59, 59);
        }
      });
    }
  }

  void _applyFilter() {
    ref.read(mediaProvider.notifier).setDateFilter(
      startDate: _startDate,
      endDate: _endDate,
    );
    Navigator.pop(context);
  }
}
