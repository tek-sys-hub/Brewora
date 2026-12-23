import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_colors.dart';
import 'status_badge.dart';

class BreworaSearchToggleButton extends StatelessWidget {
  const BreworaSearchToggleButton({
    super.key,
    required this.isOpen,
    required this.onPressed,
  });

  final bool isOpen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      splashRadius: 20,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: BreworaIcon(
          isOpen ? FontAwesomeIcons.xmark : FontAwesomeIcons.magnifyingGlass,
          key: ValueKey(isOpen),
          color: isOpen ? AppColors.accent : AppColors.textPrimary,
          size: 17,
        ),
      ),
    );
  }
}

class BreworaAnimatedSearchBar extends StatelessWidget {
  const BreworaAnimatedSearchBar({
    super.key,
    required this.isOpen,
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final bool isOpen;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      child: isOpen
          ? Padding(
              padding: const EdgeInsets.only(top: 12),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: hintText,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(14),
                    child: BreworaIcon(
                      FontAwesomeIcons.magnifyingGlass,
                      size: 14,
                    ),
                  ),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          onPressed: onClear,
                          icon: const BreworaIcon(
                            FontAwesomeIcons.xmark,
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                        )
                      : null,
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

