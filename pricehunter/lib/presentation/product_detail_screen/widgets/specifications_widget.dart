import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SpecificationsWidget extends StatefulWidget {
  final Map<String, dynamic> specifications;

  const SpecificationsWidget({
    super.key,
    required this.specifications,
  });

  @override
  State<SpecificationsWidget> createState() => _SpecificationsWidgetState();
}

class _SpecificationsWidgetState extends State<SpecificationsWidget> {
  final Set<String> _expandedSections = {};

  void _toggleSection(String section) {
    setState(() {
      _expandedSections.contains(section)
          ? _expandedSections.remove(section)
          : _expandedSections.add(section);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Specifications',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.specifications.keys.length,
            separatorBuilder: (context, index) => SizedBox(height: 1.h),
            itemBuilder: (context, index) {
              final sectionKey = widget.specifications.keys.elementAt(index);
              final sectionData =
                  widget.specifications[sectionKey] as Map<String, dynamic>;
              final isExpanded = _expandedSections.contains(sectionKey);

              return Container(
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(3.w),
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.outline,
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    // Section Header
                    InkWell(
                      onTap: () => _toggleSection(sectionKey),
                      borderRadius: BorderRadius.circular(3.w),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(4.w),
                        child: Row(
                          children: [
                            CustomIconWidget(
                              iconName: _getSectionIcon(sectionKey),
                              color: AppTheme.lightTheme.primaryColor,
                              size: 6.w,
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: Text(
                                _formatSectionTitle(sectionKey),
                                style: AppTheme.lightTheme.textTheme.titleMedium
                                    ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            CustomIconWidget(
                              iconName:
                                  isExpanded ? 'expand_less' : 'expand_more',
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                              size: 6.w,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Section Content
                    if (isExpanded) ...[
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 4.w),
                        child: Column(
                          children: sectionData.entries.map((entry) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 1.h),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      _formatSpecKey(entry.key),
                                      style: AppTheme
                                          .lightTheme.textTheme.bodyMedium
                                          ?.copyWith(
                                        color: AppTheme.lightTheme.colorScheme
                                            .onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      entry.value.toString(),
                                      style: AppTheme
                                          .lightTheme.textTheme.bodyMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _getSectionIcon(String section) {
    switch (section.toLowerCase()) {
      case 'display':
        return 'monitor';
      case 'performance':
        return 'speed';
      case 'camera':
        return 'camera_alt';
      case 'battery':
        return 'battery_full';
      case 'connectivity':
        return 'wifi';
      case 'storage':
        return 'storage';
      case 'design':
        return 'palette';
      default:
        return 'info';
    }
  }

  String _formatSectionTitle(String section) {
    return section
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }

  String _formatSpecKey(String key) {
    return key
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }
}
