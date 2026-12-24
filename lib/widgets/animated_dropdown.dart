import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// قائمة منسدلة احترافية بأنميشن انسيابي (Animated Dropdown) متوافقة مع هوية مقوتي
class AnimatedMaqwatiDropdown<T> extends StatefulWidget {
  final String label;
  final String hint;
  final T? value;
  final List<T> items;
  final String Function(T item) itemLabel;
  final IconData? prefixIcon;
  final ValueChanged<T> onChanged;

  const AnimatedMaqwatiDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.prefixIcon,
  });

  @override
  State<AnimatedMaqwatiDropdown<T>> createState() =>
      _AnimatedMaqwatiDropdownState<T>();
}

class _AnimatedMaqwatiDropdownState<T> extends State<AnimatedMaqwatiDropdown<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _expandAnim;
  late final Animation<double> _rotateAnim;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _expandAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _rotateAnim = Tween<double>(begin: 0, end: 0.5).animate(_expandAnim);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isOpen = !_isOpen;
      if (_isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = widget.value != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label.isNotEmpty) ...[
          Text(
            widget.label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.deepForest,
            ),
          ),
          const SizedBox(height: 6),
        ],
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isOpen ? AppColors.emerald : AppColors.border,
              width: _isOpen ? 1.6 : 1.0,
            ),
            boxShadow: _isOpen
                ? [
                    BoxShadow(
                      color: AppColors.emerald.withOpacity(0.14),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [],
          ),
          child: Column(
            children: [
              InkWell(
                onTap: _toggle,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  child: Row(
                    children: [
                      if (widget.prefixIcon != null) ...[
                        Icon(
                          widget.prefixIcon,
                          size: 20,
                          color: _isOpen ? AppColors.emerald : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Text(
                          hasValue ? widget.itemLabel(widget.value as T) : widget.hint,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: hasValue ? FontWeight.w700 : FontWeight.w500,
                            color: hasValue
                                ? AppColors.deepForest
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      RotationTransition(
                        turns: _rotateAnim,
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.emerald,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizeTransition(
                sizeFactor: _expandAnim,
                axisAlignment: -1.0,
                child: FadeTransition(
                  opacity: _expandAnim,
                  child: Container(
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    constraints: const BoxConstraints(maxHeight: 240),
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: widget.items.length,
                      itemBuilder: (context, index) {
                        final item = widget.items[index];
                        final selected = widget.value == item;
                        return InkWell(
                          onTap: () {
                            widget.onChanged(item);
                            _toggle();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: selected ? AppColors.softMint : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    widget.itemLabel(item),
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight:
                                          selected ? FontWeight.w800 : FontWeight.w600,
                                      color: selected
                                          ? AppColors.emerald
                                          : AppColors.deepForest,
                                    ),
                                  ),
                                ),
                                if (selected)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.emerald,
                                    size: 18,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
