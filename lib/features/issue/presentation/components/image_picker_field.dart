import 'dart:io';
import 'package:flutter/material.dart';
import 'package:loved_gorod/shared/theme/context_extension.dart';

class ImagePickerField extends StatelessWidget {
  final File? selectedImage;
  final VoidCallback onPickImage;

  const ImagePickerField({
    super.key,
    required this.selectedImage,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPickImage,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: context.customColors.bgBody,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: context.customColors.border,
            style: BorderStyle.solid,
          ),
        ),
        child: selectedImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.file(
                  selectedImage!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_rounded,
                    size: 48,
                    color: context.customColors.primaryLighter,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Добавить фото',
                    style: TextStyle(
                      color: context.customColors.primaryLight,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
