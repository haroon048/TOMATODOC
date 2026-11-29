import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';

class OtpCodeField extends StatefulWidget {
  final ValueChanged<String> onChanged;
  final bool enabled;

  const OtpCodeField({
    super.key,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  State<OtpCodeField> createState() => OtpCodeFieldState();
}

class OtpCodeFieldState extends State<OtpCodeField> {
  static const int _length = 6;

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  bool _filling = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_length, (_) => TextEditingController());
    _focusNodes = List.generate(_length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void clear() {
    for (final controller in _controllers) {
      controller.clear();
    }
    _focusNodes.first.requestFocus();
    widget.onChanged('');
  }

  String get _code => _controllers.map((c) => c.text).join();

  void _notify() => widget.onChanged(_code);

  void _fillFromPaste(int index, String pasted) {
    _filling = true;
    final digits = pasted.replaceAll(RegExp(r'[^0-9]'), '');
    var cursor = index;
    for (var i = 0; i < digits.length && cursor < _length; i++, cursor++) {
      _controllers[cursor].text = digits[i];
    }
    _filling = false;
    if (cursor < _length) {
      _focusNodes[cursor].requestFocus();
    } else {
      _focusNodes[_length - 1].unfocus();
    }
    _notify();
  }

  void _onBoxChanged(int index, String value) {
    if (_filling) return;
    if (value.length > 1) {
      _fillFromPaste(index, value);
      return;
    }
    if (value.isEmpty) {
      if (index > 0) _focusNodes[index - 1].requestFocus();
      _notify();
      return;
    }
    if (index < _length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else {
      _focusNodes[index].unfocus();
    }
    _notify();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _length; i++) ...[
          Expanded(child: _buildBox(i)),
          if (i < _length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }

  Widget _buildBox(int index) {
    return SizedBox(
      height: 56,
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace &&
              _controllers[index].text.isEmpty &&
              index > 0) {
            _focusNodes[index - 1].requestFocus();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          enabled: widget.enabled,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (value) => _onBoxChanged(index, value),
          decoration: InputDecoration(
            counterText: '',
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
