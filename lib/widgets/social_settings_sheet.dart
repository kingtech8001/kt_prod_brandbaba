import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/editor_provider.dart';

/// Modal bottom sheet for configuring poster social icon visibility, style,
/// corner placement, and active platforms.
class SocialSettingsSheet extends StatelessWidget {
  const SocialSettingsSheet({super.key});

  static const List<({String value, String label, IconData icon})> _styles = [
    (value: "normal", label: "Normal", icon: Icons.crop_free),
    (value: "circle", label: "Circle", icon: Icons.circle_outlined),
    (value: "round", label: "Round Border", icon: Icons.rounded_corner),
  ];

  static const List<({String value, String label})> _positions = [
    (value: "top_left", label: "Top Left"),
    (value: "top_right", label: "Top Right"),
    (value: "bottom_left", label: "Bottom Left"),
    (value: "bottom_right", label: "Bottom Right"),
  ];

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<EditorProvider>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              /// HEADER + SHOW/HIDE TOGGLE
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      "Social Icons",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    editor.showSocialIcons ? "Visible" : "Hidden",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: editor.showSocialIcons
                          ? Colors.orange.shade700
                          : Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Switch.adaptive(
                    value: editor.showSocialIcons,
                    activeTrackColor: Colors.orange,
                    onChanged: editor.toggleSocial,
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Done",
                      style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 16),

              /// ICON STYLE
              const Text(
                "Icon Style",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (int i = 0; i < _styles.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _optionPill(
                        label: _styles[i].label,
                        icon: _styles[i].icon,
                        selected: editor.socialStyle == _styles[i].value,
                        onTap: () => editor.setSocialStyle(_styles[i].value),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),

              /// POSITION
              const Text(
                "Position",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = (constraints.maxWidth - 8) / 2;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _positions.map((pos) {
                      return SizedBox(
                        width: itemWidth,
                        child: _optionPill(
                          label: pos.label,
                          selected: editor.socialPosition == pos.value,
                          onTap: () => editor.setSocialPosition(pos.value),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 16),

              /// PLATFORMS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Platforms",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    "${editor.selectedSocial.length}/${editor.socialIcons.length} selected",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (editor.socialIcons.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      "No social platforms available",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final itemWidth = (constraints.maxWidth - 10) / 2;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: editor.socialIcons.map((icon) {
                        final name = (icon["name"] ?? "").toString();
                        final imageUrl = (icon["image"] ?? "").toString();
                        final selected = editor.selectedSocial.any(
                          (e) => e["name"] == icon["name"],
                        );

                        return SizedBox(
                          width: itemWidth,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () =>
                                editor.toggleSocialIcon(icon, !selected),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? Colors.orange.withValues(alpha: 0.1)
                                    : Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? Colors.orange
                                      : Colors.grey.shade300,
                                  width: selected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  if (imageUrl.isNotEmpty)
                                    Image.network(
                                      imageUrl,
                                      width: 20,
                                      height: 20,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.public,
                                        size: 18,
                                        color: Colors.grey,
                                      ),
                                    )
                                  else
                                    const Icon(
                                      Icons.public,
                                      size: 18,
                                      color: Colors.grey,
                                    ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: selected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    selected
                                        ? Icons.check_box
                                        : Icons.check_box_outline_blank,
                                    size: 20,
                                    color: selected
                                        ? Colors.orange
                                        : Colors.grey.shade400,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _optionPill({
    required String label,
    IconData? icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? Colors.orange.withValues(alpha: 0.12)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? Colors.orange : Colors.grey.shade300,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 15,
                color: selected ? Colors.orange.shade800 : Colors.grey.shade700,
              ),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  color: selected ? Colors.orange.shade800 : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
