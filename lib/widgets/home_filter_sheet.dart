import 'package:flutter/material.dart';

import '../providers/members_notifier.dart';

/// Bottom sheet bộ lọc thế hệ, giới tính, trạng thái.
void showHomeFilterSheet(
  BuildContext context, {
  required MembersNotifier notifier,
  required int? filterGeneration,
  required String? filterGender,
  required String? filterStatus,
  required ValueChanged<HomeFilterState> onApply,
}) {
  final maxGen = notifier.maxGenerations;
  int? gen = filterGeneration;
  String? gender = filterGender;
  String? status = filterStatus;

  showModalBottomSheet<void>(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Bộ lọc',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (gen != null || gender != null || status != null)
                        TextButton(
                          onPressed: () {
                            gen = null;
                            gender = null;
                            status = null;
                            onApply(HomeFilterState(gen, gender, status));
                            Navigator.pop(ctx);
                          },
                          child: const Text('Xóa bộ lọc'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Thế hệ', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _FilterChip(
                        label: 'Tất cả',
                        selected: gen == null,
                        onTap: () {
                          gen = null;
                          setModalState(() {});
                        },
                      ),
                      ...List.generate(
                        maxGen.clamp(1, 10),
                        (i) {
                          final g = i + 1;
                          return _FilterChip(
                            label: 'Thế hệ $g',
                            selected: gen == g,
                            onTap: () {
                              gen = g;
                              setModalState(() {});
                            },
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Giới tính', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _FilterChip(
                        label: 'Tất cả',
                        selected: gender == null,
                        onTap: () {
                          gender = null;
                          setModalState(() {});
                        },
                      ),
                      _FilterChip(
                        label: 'Nam',
                        selected: gender == 'Nam',
                        onTap: () {
                          gender = 'Nam';
                          setModalState(() {});
                        },
                      ),
                      _FilterChip(
                        label: 'Nữ',
                        selected: gender == 'Nữ',
                        onTap: () {
                          gender = 'Nữ';
                          setModalState(() {});
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _FilterChip(
                        label: 'Tất cả',
                        selected: status == null,
                        onTap: () {
                          status = null;
                          setModalState(() {});
                        },
                      ),
                      _FilterChip(
                        label: 'Còn sống',
                        selected: status == 'alive',
                        onTap: () {
                          status = 'alive';
                          setModalState(() {});
                        },
                      ),
                      _FilterChip(
                        label: 'Đã mất',
                        selected: status == 'deceased',
                        onTap: () {
                          status = 'deceased';
                          setModalState(() {});
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      onApply(HomeFilterState(gen, gender, status));
                      Navigator.pop(ctx);
                    },
                    child: const Text('Áp dụng'),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class HomeFilterState {
  final int? generation;
  final String? gender;
  final String? status;

  const HomeFilterState(this.generation, this.gender, this.status);
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: Colors.blue.withValues(alpha: 0.3),
    );
  }
}
