import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:loved_gorod/components/app_snackbars.dart';
import 'package:loved_gorod/components/keyboard_dismisser.dart';
import 'package:loved_gorod/core/di/injection_container.dart';
import 'package:loved_gorod/features/issue/presentation/bloc/issue_bloc.dart';
import 'package:loved_gorod/features/user/presentation/bloc/user_bloc.dart';
import 'package:loved_gorod/shared/theme/context_extension.dart';

import '../components/image_picker_field.dart';

@RoutePage()
class CreateIssueScreen extends StatefulWidget implements AutoRouteWrapper {
  final LatLng? selectedLocation;
  final String? initialAddress;

  const CreateIssueScreen({
    super.key,
    this.selectedLocation,
    this.initialAddress,
  });

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<IssueBloc>(),
      child: this,
    );
  }

  @override
  State<CreateIssueScreen> createState() => _CreateIssueScreenState();
}

class _CreateIssueScreenState extends State<CreateIssueScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _addressController = TextEditingController();

  File? _selectedImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialAddress != null && widget.initialAddress!.isNotEmpty) {
      _addressController.text = widget.initialAddress!;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userState = context.read<UserBloc>().state;
    final authorId = userState is UserAuthenticated ? userState.user.id : 'unknown';

    context.read<IssueBloc>().add(
          CreateIssue(
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            address: _addressController.text.trim(),
            imagePath: _selectedImage?.path,
            authorId: authorId,
            latitude: widget.selectedLocation?.latitude,
            longitude: widget.selectedLocation?.longitude,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<IssueBloc, IssueState>(
      listener: (context, state) {
        if (state is IssueActionSuccess) {
          setState(() => _isLoading = false);
          context.router.pop(true);
        } else if (state is IssueActionError) {
          setState(() => _isLoading = false);
          AppSnackbars.showError(context, state.message);
        }
      },
      child: Scaffold(
        backgroundColor: context.customColors.bgSurface,
        appBar: AppBar(
          title: Text(
            'Новое обращение',
            style: TextStyle(fontWeight: FontWeight.bold, color: context.customColors.textPrimary),
          ),
          centerTitle: true,
          backgroundColor: context.customColors.bgSurface,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.close_rounded, color: context.customColors.textPrimary),
            onPressed: () => context.router.pop(),
          ),
        ),
        body: SafeArea(
          child: KeyboardDismisser(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24.0),
                children: [
                  TextFormField(
                    controller: _addressController,
                    maxLines: null,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Местоположение',
                      labelStyle: TextStyle(
                        color: context.customColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                      prefixIcon: Container(
                        margin: const EdgeInsets.all(12),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.customColors.bgSurface,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.location_on_rounded,
                          color: context.customColors.primary,
                          size: 20,
                        ),
                      ),
                      filled: true,
                      fillColor: context.customColors.bgBody,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: context.customColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: context.customColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: context.customColors.primary,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 16,
                      ),
                    ),
                    validator: (v) =>
                        v!.isEmpty ? 'Адрес не может быть пустым' : null,
                  ),
                  const SizedBox(height: 24),
                  ImagePickerField(
                    selectedImage: _selectedImage,
                    onPickImage: _pickImage,
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _titleController,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Название проблемы',
                      labelStyle: TextStyle(color: context.customColors.textSecondary),
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: context.customColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: context.customColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: context.customColors.primary,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: context.customColors.bgSurface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                    ),
                    validator: (v) =>
                        v!.isEmpty ? 'Напишите краткое название' : null,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _descController,
                    maxLines: 5,
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      labelText: 'Опишите проблему подробнее',
                      labelStyle: TextStyle(color: context.customColors.textSecondary),
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: context.customColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: context.customColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: context.customColors.primary,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: context.customColors.bgSurface,
                      contentPadding: const EdgeInsets.all(20),
                    ),
                    validator: (v) =>
                        v!.isEmpty ? 'Описание обязательно' : null,
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    height: 56,
                    child: FilledButton(
                      onPressed: _isLoading ? null : _submit,
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Отправить обращение',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
