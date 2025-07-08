import 'package:flutter/material.dart';

class DurationSelector extends StatefulWidget {
  final Duration? initialDuration;
  final Function(Duration) onChanged;
  final bool includeSeconds;

  const DurationSelector({
    super.key,
    this.initialDuration,
    required this.onChanged,
    this.includeSeconds = false,
  });

  @override
  State<DurationSelector> createState() => _DurationSelectorState();
}

class _DurationSelectorState extends State<DurationSelector> {
  late int _hours;
  late int _minutes;
  late int _seconds;

  @override
  void initState() {
    super.initState();
    _hours = widget.initialDuration?.inHours ?? 0;
    _minutes =
        widget.initialDuration != null
            ? widget.initialDuration!.inMinutes % 60
            : 0;
    _seconds =
        widget.initialDuration != null
            ? widget.initialDuration!.inSeconds % 60
            : 0;
  }

  void _updateDuration() {
    final duration = Duration(
      hours: _hours,
      minutes: _minutes,
      seconds: _seconds,
    );
    widget.onChanged(duration);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Hours dropdown
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonFormField<int>(
              decoration: InputDecoration(
                labelText: 'Hours',
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              value: _hours,
              items: List.generate(
                24,
                (i) => DropdownMenuItem(value: i, child: Text('$i')),
              ),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _hours = val);
                  _updateDuration();
                }
              },
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Minutes dropdown
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonFormField<int>(
              decoration: InputDecoration(
                labelText: 'Minutes',
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              value: _minutes,
              items: List.generate(
                60,
                (i) => DropdownMenuItem(value: i, child: Text('$i')),
              ),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _minutes = val);
                  _updateDuration();
                }
              },
            ),
          ),
        ),

        // Optional seconds dropdown
        if (widget.includeSeconds) ...[
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonFormField<int>(
                decoration: InputDecoration(
                  labelText: 'Seconds',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                value: _seconds,
                items: List.generate(
                  60,
                  (i) => DropdownMenuItem(value: i, child: Text('$i')),
                ),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _seconds = val);
                    _updateDuration();
                  }
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}
