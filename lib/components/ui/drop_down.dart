import 'package:material_ui/material_ui.dart';

class DropDown extends StatefulWidget {
  const DropDown({
    super.key,
    this.labelText,
    this.itemList,
    this.selectedText,
    this.dropDownWidth,
    this.initialValue,
    this.dropDownHeight,
    this.floatingLabelBehavior,
    this.leadingIcon,
  });

  final String? labelText;
  final List<String>? itemList;
  final Function(String selectedText)? selectedText;
  final double? dropDownWidth;
  final String? initialValue;
  final double? dropDownHeight;
  final FloatingLabelBehavior? floatingLabelBehavior;
  final IconData? leadingIcon;

  @override
  State<DropDown> createState() => _DropDownState();
}

class _DropDownState extends State<DropDown> {
  static const double _defaultHeight = 52;

  @override
  Widget build(BuildContext context) {
    final items = widget.itemList ?? const <String>[];
    final height = widget.dropDownHeight ?? _defaultHeight;
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Colors.black26),
    );

    return SizedBox(
      height: height,
      child: DropdownMenu<String>(
        width: widget.dropDownWidth,
        expandedInsets: widget.dropDownWidth == null ? EdgeInsets.zero : null,
        initialSelection: items.contains(widget.initialValue)
            ? widget.initialValue
            : null,
        label: widget.labelText == null ? null : Text(widget.labelText!),
        leadingIcon: widget.leadingIcon == null
            ? null
            : Icon(widget.leadingIcon, size: 20, color: Colors.black54),
        trailingIcon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          size: 20,
          color: Colors.black54,
        ),
        selectedTrailingIcon: const Icon(
          Icons.keyboard_arrow_up_rounded,
          size: 20,
          color: Colors.black54,
        ),
        enableFilter: false,
        enableSearch: false,
        menuHeight: 280,
        textStyle: const TextStyle(color: Colors.black, fontSize: 14),
        inputDecorationTheme: InputDecorationTheme(
          isDense: true,
          filled: true,
          fillColor: Colors.black.withValues(alpha: 0.035),
          floatingLabelBehavior: widget.floatingLabelBehavior,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          constraints: BoxConstraints.tightFor(height: height),
          border: outline,
          enabledBorder: outline,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.black, width: 1.5),
          ),
          labelStyle: const TextStyle(color: Colors.black54),
          floatingLabelStyle: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        dropdownMenuEntries: items
            .map(
              (item) => DropdownMenuEntry<String>(
                value: item,
                label: item,
              ),
            )
            .toList(growable: false),
        onSelected: (value) {
          if (value != null) {
            widget.selectedText?.call(value);
          }
        },
      ),
    );
  }
}
