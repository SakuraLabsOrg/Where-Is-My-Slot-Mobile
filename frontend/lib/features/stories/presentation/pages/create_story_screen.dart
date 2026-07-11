import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../domain/entities/story_entity.dart';
import '../bloc/stories_bloc.dart';
import '../bloc/stories_event.dart';

class CreateStoryScreen extends StatefulWidget {
  const CreateStoryScreen({super.key});

  @override
  State<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends State<CreateStoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  
  XFile? _selectedMedia;
  StoryMediaType _selectedType = StoryMediaType.image;
  final _textController = TextEditingController();
  final _ctaLabelController = TextEditingController();
  final _ctaUrlController = TextEditingController();
  
  bool _isPublishing = false;

  void _pickMedia() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() => _selectedMedia = file);
    }
  }

  void _publish() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isPublishing = true);
    
    final newStory = StoryEntity(
      id: 'story-${DateTime.now().millisecondsSinceEpoch}',
      businessId: 'mock-biz-nike-id',
      businessName: 'Nike Store',
      businessLogoUrl: 'https://placehold.co/150x150/7C3AED/FFFFFF/png?text=Nike',
      mediaUrl: _selectedMedia?.path ?? 'https://placehold.co/600x1000/7C3AED/FFFFFF/png?text=Preview',
      mediaType: _selectedType,
      textContent: _textController.text.isNotEmpty ? _textController.text : null,
      ctaLabel: _ctaLabelController.text.isNotEmpty ? _ctaLabelController.text : null,
      ctaUrl: _ctaUrlController.text.isNotEmpty ? _ctaUrlController.text : null,
      createdAt: DateTime.now(),
      expiryTime: DateTime.now().add(const Duration(hours: 24)),
    );

    getIt<StoriesBloc>().add(StoryPublished(newStory));
    
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      setState(() => _isPublishing = false);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Story'),
        actions: [
          TextButton(
            onPressed: _isPublishing ? null : _publish,
            child: Text(
              _isPublishing ? 'Publishing...' : 'Publish',
              style: TextStyle(
                color: _isPublishing ? Colors.grey : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(5.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Story Type:', style: theme.textTheme.titleMedium),
              DropdownButtonFormField<StoryMediaType>(
                value: _selectedType,
                items: StoryMediaType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.name.toUpperCase()))).toList(),
                onChanged: (val) => setState(() => _selectedType = val!),
              ),
              SizedBox(height: 3.h),

              if (_selectedType == StoryMediaType.text)
                TextFormField(
                  controller: _textController,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Story Text Content', border: OutlineInputBorder()),
                  validator: (val) => val == null || val.isEmpty ? 'Please enter story text' : null,
                )
              else ...[
                Text('Story Media:', style: theme.textTheme.titleMedium),
                SizedBox(height: 1.h),
                GestureDetector(
                  onTap: _pickMedia,
                  child: Container(
                    height: 20.h,
                    width: double.infinity,
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(12)),
                    child: _selectedMedia != null
                        ? Center(child: Text('Media selected: ${_selectedMedia!.name}'))
                        : const Icon(Icons.add_a_photo, size: 40),
                  ),
                ),
              ],
              SizedBox(height: 3.h),

              Text('Call To Action (CTA):', style: theme.textTheme.titleMedium),
              TextFormField(
                controller: _ctaLabelController,
                decoration: const InputDecoration(labelText: 'CTA Label (e.g. Swipe Up, Claim Offer)'),
              ),
              TextFormField(
                controller: _ctaUrlController,
                decoration: const InputDecoration(labelText: 'CTA Deep Link (e.g. /offer-detail)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
