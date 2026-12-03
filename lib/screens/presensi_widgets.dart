import 'package:flutter/material.dart';

class EventStatusBadge extends StatelessWidget {
  final bool isSelesai;

  const EventStatusBadge({super.key, required this.isSelesai});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isSelesai
            ? scheme.surfaceContainerHighest
            : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isSelesai ? 'Selesai' : 'Akan Datang',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: isSelesai
                  ? scheme.onSurfaceVariant
                  : scheme.onPrimaryContainer,
            ),
      ),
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
    final rasio = pendaftar == 0 ? 0.0 : (hadir / pendaftar).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Hadir: $hadir / $pendaftar pendaftar',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              '${persen.toStringAsFixed(1)}%',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: rasio),
      ],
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
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: const Icon(Icons.search),
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      onChanged: onChanged,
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
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: options
            .map(
              (opt) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(opt.label),
                  selected: selected == opt.value,
                  onSelected: (_) => onSelected(opt.value),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
