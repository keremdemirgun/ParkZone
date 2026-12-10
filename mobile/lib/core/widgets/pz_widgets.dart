import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_state.dart';
import '../theme/pz_theme.dart';

class PzScope extends InheritedNotifier<AppState> {
  const PzScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PzScope>();
    assert(scope != null, 'No PzScope found in widget tree');
    return scope!.notifier!;
  }

  static AppState read(BuildContext context) {
    final element =
        context.getElementForInheritedWidgetOfExactType<PzScope>();
    assert(element != null, 'No PzScope found in widget tree');
    return (element!.widget as PzScope).notifier!;
  }
}

Future<T?> pzPush<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));
}

class PzBackButton extends StatelessWidget {
  final VoidCallback onTap;
  const PzBackButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Pz.cardOf(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Pz.lineOf(context)),
        ),
        child: Icon(Icons.chevron_left, color: Pz.textOf(context), size: 26),
      ),
    );
  }
}

class PzButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool outline;
  final bool loading;

  const PzButton({
    super.key,
    required this.text,
    required this.onTap,
    this.outline = false,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(30));
    final accent = Pz.linkOf(context);
    final effectiveTap = loading ? null : onTap;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: outline
          ? OutlinedButton(
              onPressed: effectiveTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: accent,
                backgroundColor: Pz.cardOf(context),
                side: BorderSide(color: accent, width: 1.4),
                shape: shape,
              ),
              child: loading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: accent,
                      ),
                    )
                  : Text(text, style: labelStyle),
            )
          : ElevatedButton(
              onPressed: effectiveTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: Pz.blue,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Pz.blue.withValues(alpha: 0.6),
                disabledForegroundColor: Colors.white,
                elevation: 0,
                shape: shape,
              ),
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : Text(text, style: labelStyle),
            ),
    );
  }
}

class PzField extends StatefulWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String? hint;
  final bool secure;
  final TextInputType? keyboard;
  final TextCapitalization caps;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? formatters;
  final int maxLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;

  const PzField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.hint,
    this.secure = false,
    this.keyboard,
    this.caps = TextCapitalization.none,
    this.validator,
    this.formatters,
    this.maxLines = 1,
    this.maxLength,
    this.onChanged,
  });

  @override
  State<PzField> createState() => _PzFieldState();
}

class _PzFieldState extends State<PzField> {
  bool _hide = true;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: 1.4),
      );

  @override
  Widget build(BuildContext context) {
    final focus = isDark(context) ? const Color(0xFF4C7BFF) : Pz.blue;
    final line = Pz.lineOf(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Pz.textOf(context),
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: widget.controller,
            obscureText: widget.secure && _hide,
            keyboardType: widget.keyboard,
            textCapitalization: widget.caps,
            inputFormatters: widget.formatters,
            validator: widget.validator,
            maxLines: widget.secure ? 1 : widget.maxLines,
            maxLength: widget.maxLength,
            onChanged: widget.onChanged,
            autocorrect: false,
            enableSuggestions: !widget.secure,
            style: TextStyle(fontSize: 15, color: Pz.textOf(context)),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: const TextStyle(
                fontSize: 14,
                color: Color(0xFF94A3B8),
              ),
              prefixIcon: Icon(widget.icon, size: 20, color: Pz.subOf(context)),
              suffixIcon: widget.secure
                  ? IconButton(
                      icon: Icon(
                        _hide
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                        color: Pz.subOf(context),
                      ),
                      onPressed: () => setState(() => _hide = !_hide),
                    )
                  : null,
              filled: true,
              fillColor: Pz.cardOf(context),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 17,
                horizontal: 14,
              ),
              border: _border(line),
              enabledBorder: _border(line),
              focusedBorder: _border(focus),
              errorBorder: _border(Pz.err),
              focusedErrorBorder: _border(Pz.err),
              errorStyle: const TextStyle(fontSize: 12, color: Pz.err),
            ),
          ),
        ],
      ),
    );
  }
}

class PzPage extends StatelessWidget {
  final String title;
  final String sub;
  final VoidCallback? onBack;
  final Widget? trailing;
  final List<Widget> children;

  const PzPage({
    super.key,
    required this.title,
    required this.sub,
    this.onBack,
    this.trailing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Pz.bgOf(context),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (onBack != null || trailing != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (onBack != null)
                        PzBackButton(onTap: onBack!)
                      else
                        const SizedBox.shrink(),
                      if (trailing != null) trailing!,
                    ],
                  ),
                ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  color: Pz.textOf(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                sub,
                style: TextStyle(
                  fontSize: 14.5,
                  color: Pz.subOf(context),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class PzStatusBanner extends StatelessWidget {
  final String message;
  final bool isError;
  final bool isSuccess;

  const PzStatusBanner({
    super.key,
    required this.message,
    this.isError = true,
    this.isSuccess = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSuccess ? Pz.success : (isError ? Pz.err : Pz.blue);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark(context) ? 0.18 : 0.09),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isSuccess
                ? Icons.check_circle_outline
                : (isError ? Icons.error_outline : Icons.info_outline),
            color: color,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark(context) ? Colors.white : color,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
