import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class EventStatusBadge extends StatelessWidget {
  final bool isSelesai;

  const EventStatusBadge({super.key, required this.isSelesai});

  @override
  Widget build(BuildContext context) {
    return StatusPill(
      label: isSelesai ? 'Selesai' : 'Akan Datang',
      tone: isSelesai ? PillTone.neutral : PillTone.primary,
    );
  }
}

class KehadiranProgress extends StatelessWidget {
  final int hadir;
  final int pendaftar;

  const KehadiranProgress({
    super.key,
    required this.hadir,
    required this.pendaftar,
  });

  @override
  Widget build(BuildContext context) {
    final persen = pendaftar == 0 ? 0.0 : (hadir / pendaftar) * 100;
    return LabeledProgress(
      label: 'Hadir: $hadir / $pendaftar pendaftar',
      trailing: '${persen.toStringAsFixed(1)}%',
      value: ratio(hadir, pendaftar),
      color: context.success,
    );
  }
}

class SearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String> onChanged;

  const SearchField({
    super.key,
    this.controller,
    required this.hintText,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: const Icon(Icons.search),
        fillColor: context.cs.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

class StatusFilterRow<T> extends StatelessWidget {
  final T selected;
  final List<({T value, String label})> options;
  final ValueChanged<T> onSelected;

  const StatusFilterRow({
    super.key,
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final opt in options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _FilterPill(
                label: opt.label,
                selected: selected == opt.value,
                onTap: () => onSelected(opt.value),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    return Material(
      color: selected ? cs.primary : cs.surface,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? cs.primary : cs.outlineVariant),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            label,
            style: context.tt.labelLarge?.copyWith(
              color: selected ? cs.onPrimary : cs.onSurface,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
