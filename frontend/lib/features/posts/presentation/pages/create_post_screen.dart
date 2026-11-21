import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../domain/entities/post_entity.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  
  final List<XFile> _selectedFiles = [];
  PostType _selectedType = PostType.normal;
  final _captionController = TextEditingController();
  final _locationController = TextEditingController();
  
  bool _isPublishing = false;

  void _pickImages() async {
    final files = await _picker.pickMultiImage();
    if (files.isNotEmpty) {
      setState(() => _selectedFiles.addAll(files));
    }
  }

  void _publish() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isPublishing = true);
    
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));
    
    if (mounted) {
      setState(() => _isPublishing = false);
      AppSnackBar.show(
        context,
        message: 'Post published successfully!',
        type: SnackBarType.success,
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Post'),
        actions: [
          TextButton(
            onPressed: _isPublishing ? null : _publish,
            child: Text(
              _isPublishing ? 'Posting...' : 'Post',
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
              Text('Post Classification:', style: theme.textTheme.titleMedium),
              DropdownButtonFormField<PostType>(
                initialValue: _selectedType,
                items: PostType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.name.toUpperCase()))).toList(),
                onChanged: (val) => setState(() => _selectedType = val!),
              ),
              SizedBox(height: 3.h),

              TextFormField(
                controller: _captionController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Write a caption...', border: OutlineInputBorder()),
                validator: (val) => val == null || val.isEmpty ? 'Please enter a caption' : null,
              ),
              SizedBox(height: 3.h),

              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Add Location Tag', prefixIcon: Icon(Icons.location_on)),
              ),
              SizedBox(height: 3.h),

              Text('Photos & Media:', style: theme.textTheme.titleMedium),
              SizedBox(height: 1.5.h),
              GestureDetector(
                onTap: _pickImages,
                child: Container(
                  height: 12.h,
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(12)),
                  child: const Center(child: Icon(Icons.add_photo_alternate_outlined, size: 36)),
                ),
              ),
              if (_selectedFiles.isNotEmpty) ...[
                SizedBox(height: 2.h),
                SizedBox(
                  height: 10.h,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectedFiles.length,
                    itemBuilder: (context, idx) => Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 10.h,
                          color: Colors.grey[800],
                          alignment: Alignment.center,
                          child: Text(_selectedFiles[idx].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
