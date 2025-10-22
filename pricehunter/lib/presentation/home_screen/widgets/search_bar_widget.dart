import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SearchBarWidget extends StatefulWidget {
  final String currentLanguage;
  final Function(String) onSearchSubmitted;
  final VoidCallback onCameraPressed;
  final VoidCallback onVoicePressed;

  const SearchBarWidget({
    super.key,
    required this.currentLanguage,
    required this.onSearchSubmitted,
    required this.onCameraPressed,
    required this.onVoicePressed,
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  late AnimationController _voiceAnimationController;
  late Animation<double> _voiceAnimation;

  @override
  void initState() {
    super.initState();
    _voiceAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _voiceAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
          parent: _voiceAnimationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _voiceAnimationController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _handleVoiceSearch() async {
    if (_isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    try {
      bool hasPermission = false;

      if (kIsWeb) {
        hasPermission = true;
      } else {
        final status = await Permission.microphone.request();
        hasPermission = status.isGranted;
      }

      if (hasPermission && await _audioRecorder.hasPermission()) {
        if (kIsWeb) {
          await _audioRecorder.start(
            const RecordConfig(encoder: AudioEncoder.wav),
            path: 'voice_search.wav',
          );
        } else {
          await _audioRecorder.start(
            const RecordConfig(),
            path: 'voice_search.wav',
          );
        }

        setState(() => _isRecording = true);
        _voiceAnimationController.repeat(reverse: true);
        widget.onVoicePressed();
      }
    } catch (e) {
      // Silent fail - show user-friendly message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.currentLanguage == 'AR'
                  ? 'غير متاح حاليا'
                  : 'Non disponible actuellement',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() => _isRecording = false);
      _voiceAnimationController.stop();
      _voiceAnimationController.reset();

      if (path != null) {
        // Process voice search result
        _searchController.text = widget.currentLanguage == 'AR'
            ? 'البحث الصوتي...'
            : 'Recherche vocale...';
        widget.onSearchSubmitted(_searchController.text);
      }
    } catch (e) {
      setState(() => _isRecording = false);
      _voiceAnimationController.stop();
      _voiceAnimationController.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        textDirection: widget.currentLanguage == 'AR'
            ? TextDirection.rtl
            : TextDirection.ltr,
        onSubmitted: widget.onSearchSubmitted,
        decoration: InputDecoration(
          hintText: widget.currentLanguage == 'AR'
              ? 'ابحث عن المنتجات التقنية...'
              : 'Rechercher des produits tech...',
          hintStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface
                .withValues(alpha: 0.6),
          ),
          prefixIcon: widget.currentLanguage == 'AR'
              ? null
              : Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'search',
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.6),
                    size: 20,
                  ),
                ),
          suffixIcon: widget.currentLanguage == 'AR'
              ? Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'search',
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.6),
                    size: 20,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _voiceAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _isRecording ? _voiceAnimation.value : 1.0,
                          child: IconButton(
                            onPressed: _handleVoiceSearch,
                            icon: CustomIconWidget(
                              iconName: _isRecording ? 'stop' : 'mic',
                              color: _isRecording
                                  ? AppTheme.lightTheme.colorScheme.error
                                  : AppTheme.lightTheme.colorScheme.primary,
                              size: 20,
                            ),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      onPressed: widget.onCameraPressed,
                      icon: CustomIconWidget(
                        iconName: 'camera_alt',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                  ],
                ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        ),
        style: AppTheme.lightTheme.textTheme.bodyMedium,
      ),
    );
  }
}