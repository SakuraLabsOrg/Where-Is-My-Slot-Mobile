import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';
import '../../domain/entities/story_entity.dart';
import '../bloc/stories_bloc.dart';
import '../bloc/stories_event.dart';

class CreateStoryScreen extends StatefulWidget {
  const CreateStoryScreen({super.key});

  @override
  State<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends State<CreateStoryScreen>
    with TickerProviderStateMixin {
  StoryMediaType _selectedType = StoryMediaType.image;
  final _captionController = TextEditingController();
  final _ctaLabelController = TextEditingController();
  final _ctaUrlController = TextEditingController();
  int _durationHours = 24;
  bool _isPublishing = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final List<Map<String, dynamic>> _storyTypes = [
    {'type': StoryMediaType.image, 'icon': Icons.image_rounded, 'label': 'Photo', 'color': const Color(0xFF8B5CF6)},
    {'type': StoryMediaType.video, 'icon': Icons.videocam_rounded, 'label': 'Video', 'color': const Color(0xFFEF4444)},
    {'type': StoryMediaType.text, 'icon': Icons.format_quote_rounded, 'label': 'Text', 'color': const Color(0xFF3B82F6)},
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _captionController.dispose();
    _ctaLabelController.dispose();
    _ctaUrlController.dispose();
    super.dispose();
  }

  void _publish() async {
    if (_selectedType == StoryMediaType.text && _captionController.text.trim().isEmpty) {
      AppSnackBar.show(context, message: 'Please enter a caption for your story.', type: SnackBarType.warning);
      return;
    }
    setState(() => _isPublishing = true);

    final story = StoryEntity(
      id: 'story-${DateTime.now().millisecondsSinceEpoch}',
      businessId: 'mock-biz-id',
      businessName: 'My Business',
      businessLogoUrl: 'https://placehold.co/150x150/8B5CF6/FFFFFF/png?text=B',
      mediaUrl: 'https://placehold.co/600x1000/8B5CF6/FFFFFF/png?text=Story',
      mediaType: _selectedType,
      textContent: _captionController.text.isNotEmpty ? _captionController.text : null,
      ctaLabel: _ctaLabelController.text.isNotEmpty ? _ctaLabelController.text : null,
      ctaUrl: _ctaUrlController.text.isNotEmpty ? _ctaUrlController.text : null,
      createdAt: DateTime.now(),
      expiryTime: DateTime.now().add(Duration(hours: _durationHours)),
    );

    getIt<StoriesBloc>().add(StoryPublished(story));
    await Future.delayed(const Duration(milliseconds: 900));

    if (mounted) {
      setState(() => _isPublishing = false);
      AppSnackBar.show(context, message: '🎉 Your story is now live!', type: SnackBarType.success);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const AppBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (_, __) => Opacity(
                opacity: _pulseAnimation.value,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                ),
              ),
            ),
            SizedBox(width: 2.w),
            Text(
              'Flash Story',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 4.w),
            child: GestureDetector(
              onTap: _isPublishing ? null : _publish,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _isPublishing ? 'Publishing...' : 'Go Live',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13.sp,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Story Preview Card ─────────────────────────────────────────
            Container(
              width: double.infinity,
              height: 22.h,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFF4C1D95)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20.sp),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _storyTypes.firstWhere((t) => t['type'] == _selectedType)['icon'] as IconData,
                          color: Colors.white.withValues(alpha: 0.5),
                          size: 32.sp,
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          'Tap below to choose media',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13.sp),
                        ),
                        if (_captionController.text.isNotEmpty) ...[
                          SizedBox(height: 1.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            child: Text(
                              _captionController.text,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // LIVE badge
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 0.4.h),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (_, __) => Opacity(
                              opacity: _pulseAnimation.value,
                              child: const Icon(Icons.circle, color: Colors.white, size: 6),
                            ),
                          ),
                          SizedBox(width: 1.w),
                          const Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1)),
                        ],
                      ),
                    ),
                  ),
                  // Duration badge
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 0.4.h),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.schedule_rounded, color: Colors.white, size: 11),
                          SizedBox(width: 1.w),
                          Text('${_durationHours}h', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 2.5.h),

            // ── Story Type Selector ────────────────────────────────────────
            _buildSection('Story Type', borderColor, cardBg, child: Row(
              children: _storyTypes.map((t) {
                final isSelected = t['type'] == _selectedType;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedType = t['type'] as StoryMediaType),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.only(right: t['type'] != StoryMediaType.text ? 2.w : 0),
                      padding: EdgeInsets.symmetric(vertical: 1.2.h),
                      decoration: BoxDecoration(
                        color: isSelected ? (t['color'] as Color).withValues(alpha: 0.12) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12.sp),
                        border: Border.all(
                          color: isSelected ? t['color'] as Color : borderColor,
                          width: isSelected ? 2 : 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(t['icon'] as IconData, color: isSelected ? t['color'] as Color : theme.colorScheme.onSurface.withValues(alpha: 0.4), size: 18.sp),
                          SizedBox(height: 0.5.h),
                          Text(t['label'] as String, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: isSelected ? t['color'] as Color : theme.colorScheme.onSurface.withValues(alpha: 0.5))),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            )),
            SizedBox(height: 2.h),

            // ── Caption / Text Content ─────────────────────────────────────
            _buildSection('Caption', borderColor, cardBg, child: TextFormField(
              controller: _captionController,
              maxLines: 3,
              maxLength: 150,
              onChanged: (_) => setState(() {}),
              style: TextStyle(fontSize: 14.sp, color: theme.colorScheme.onSurface),
              decoration: InputDecoration(
                hintText: 'Write something to show on your story…',
                hintStyle: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.35), fontSize: 13.sp),
                border: InputBorder.none,
                counterStyle: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.3), fontSize: 11.sp),
              ),
            )),
            SizedBox(height: 2.h),

            // ── Duration Selector ─────────────────────────────────────────
            _buildSection('Story Duration', borderColor, cardBg, child: Row(
              children: [6, 12, 24, 48].map((h) {
                final isSelected = _durationHours == h;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _durationHours = h),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.only(right: h != 48 ? 2.w : 0),
                      padding: EdgeInsets.symmetric(vertical: 1.2.h),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF8B5CF6).withValues(alpha: 0.12) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10.sp),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF8B5CF6) : borderColor,
                          width: isSelected ? 2 : 1.5,
                        ),
                      ),
                      child: Text(
                        '${h}h',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? const Color(0xFF8B5CF6) : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            )),
            SizedBox(height: 2.h),

            // ── CTA (optional) ────────────────────────────────────────────
            _buildSection('Call-to-Action (Optional)', borderColor, cardBg, child: Column(
              children: [
                TextField(
                  controller: _ctaLabelController,
                  style: TextStyle(fontSize: 13.sp, color: theme.colorScheme.onSurface),
                  decoration: InputDecoration(
                    labelText: 'Button Label (e.g. "Claim Offer")',
                    labelStyle: TextStyle(fontSize: 13.sp),
                    border: InputBorder.none,
                  ),
                ),
                Divider(color: borderColor, height: 1),
                TextField(
                  controller: _ctaUrlController,
                  style: TextStyle(fontSize: 13.sp, color: theme.colorScheme.onSurface),
                  decoration: InputDecoration(
                    labelText: 'Deep Link (e.g. /parking/details)',
                    labelStyle: TextStyle(fontSize: 13.sp),
                    border: InputBorder.none,
                  ),
                ),
              ],
            )),
            SizedBox(height: 4.h),

            // ── Publish Button ─────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 6.h,
              child: Container(
                decoration: BoxDecoration(
                  gradient: _isPublishing
                      ? null
                      : const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)]),
                  color: _isPublishing ? Colors.grey.withValues(alpha: 0.3) : null,
                  borderRadius: BorderRadius.circular(14.sp),
                ),
                child: ElevatedButton.icon(
                  onPressed: _isPublishing ? null : _publish,
                  icon: Icon(_isPublishing ? Icons.hourglass_empty : Icons.rocket_launch_rounded, color: Colors.white),
                  label: Text(
                    _isPublishing ? 'Publishing your story…' : 'Go Live Now',
                    style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.sp)),
                  ),
                ),
              ),
            ),
            SizedBox(height: 3.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, Color borderColor, Color cardBg, {required Widget child}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface.withValues(alpha: 0.75))),
        SizedBox(height: 1.h),
        Container(
          padding: EdgeInsets.all(3.5.w),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(14.sp),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: child,
        ),
      ],
    );
  }
}
