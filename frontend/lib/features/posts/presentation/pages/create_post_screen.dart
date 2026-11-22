import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/network/network_result.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../business/data/datasources/business_remote_datasource.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_event.dart';
import '../../data/datasources/posts_remote_datasource.dart';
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

  @override
  void dispose() {
    _captionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _pickImages() async {
    final files = await _picker.pickMultiImage();
    if (files.isNotEmpty) {
      setState(() => _selectedFiles.addAll(files));
    }
  }

  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isPublishing = true);

    String? uploadedImageUrl;
    if (_selectedFiles.isNotEmpty) {
      final uploadRes = await getIt<BusinessRemoteDataSource>().uploadImage(
        File(_selectedFiles.first.path),
      );
      if (uploadRes is Success<Map<String, dynamic>>) {
        final data = uploadRes.data['data'];
        if (data is Map<String, dynamic>) {
          uploadedImageUrl = (data['url'] ?? data['imageUrl'])?.toString();
        } else {
          uploadedImageUrl = (uploadRes.data['url'] ?? uploadRes.data['imageUrl'])?.toString();
        }
      } else if (uploadRes is Failure<Map<String, dynamic>>) {
        if (mounted) {
          setState(() => _isPublishing = false);
          AppSnackBar.show(
            context,
            message: uploadRes.exception.message,
            type: SnackBarType.error,
          );
        }
        return;
      }
    }

    final location = _locationController.text.trim();
    final result = await getIt<PostsRemoteDataSource>().createPost(
      text: _captionController.text.trim(),
      image: uploadedImageUrl,
      tags: [_selectedType.name],
      location: location.isNotEmpty ? location : null,
    );

    if (!mounted) return;
    setState(() => _isPublishing = false);

    if (result is Success<Map<String, dynamic>>) {
      context.read<HomeBloc>().add(LoadHomeData());
      AppSnackBar.show(
        context,
        message: 'Post published successfully!',
        type: SnackBarType.success,
      );
      context.pop();
    } else if (result is Failure<Map<String, dynamic>>) {
      AppSnackBar.show(
        context,
        message: result.exception.message,
        type: SnackBarType.error,
      );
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
