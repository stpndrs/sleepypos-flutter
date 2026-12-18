import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sleepypos/app/theme.dart';

class CustomImagePicker extends StatefulWidget {
  final String label;
  final bool isRequired;
  final XFile? initialValue;
  final String? initialImageUrl;
  final ValueChanged<XFile?>? onChanged;
  final VoidCallback? onRemove;
  final bool isDisabled;
  final FormFieldValidator<XFile?>? validator;

  const CustomImagePicker({
    super.key,
    required this.label,
    this.isRequired = false,
    this.initialValue,
    this.initialImageUrl,
    this.onChanged,
    this.onRemove,
    this.isDisabled = false,
    this.validator,
  });

  @override
  State<CustomImagePicker> createState() => _CustomImagePickerState();
}

class _CustomImagePickerState extends State<CustomImagePicker> {
  Uint8List? _localImageBytes;

  Future<void> _pickImage(FormFieldState<XFile?> state) async {
    if (widget.isDisabled) return;

    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      if (!mounted) return;
      setState(() {
        _localImageBytes = bytes;
      });
      state.didChange(pickedFile);
      widget.onChanged?.call(pickedFile);
    }
  }

  void _removeImage(FormFieldState<XFile?> state) {
    if (widget.isDisabled) return;

    setState(() {
      _localImageBytes = null;
    });
    state.didChange(null);

    if (widget.onRemove != null) {
      widget.onRemove!();
    } else {
      widget.onChanged?.call(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<XFile?>(
      initialValue: widget.initialValue,
      validator: widget.validator,
      builder: (FormFieldState<XFile?> state) {
        final hasLocalImage = state.value != null && _localImageBytes != null;
        final hasNetworkImage =
            !hasLocalImage &&
            widget.initialImageUrl != null &&
            widget.initialImageUrl!.isNotEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                text: widget.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.blackColor,
                ),
                children: [
                  if (widget.isRequired)
                    const TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: widget.isDisabled ? null : () => _pickImage(state),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: state.hasError ? Colors.red : Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    hasLocalImage
                        ? _buildLocalPreview(state)
                        : hasNetworkImage
                        ? _buildNetworkPreview(state)
                        : _buildEmptyPlaceholder(),
                    if (widget.isDisabled)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(10.5),
                        ),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              ),
            ),
            if (state.hasError) ...[
              const SizedBox(height: 6),
              Text(
                state.errorText!,
                style: TextStyle(
                  color: AppTheme.dangerColor,
                  fontFamily: 'Onest',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildDeleteButton(FormFieldState<XFile?> state) {
    return Positioned(
      top: 8,
      right: 8,
      child: IconButton(
        onPressed: widget.isDisabled ? null : () => _removeImage(state),
        icon: const Icon(Icons.delete_outline, color: Colors.white, size: 20),
        style: IconButton.styleFrom(
          backgroundColor: Colors.black.withValues(alpha: 0.6),
          padding: const EdgeInsets.all(6),
        ),
      ),
    );
  }

  Widget _buildLocalPreview(FormFieldState<XFile?> state) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10.5),
          child: Image.memory(_localImageBytes!, fit: BoxFit.cover),
        ),
        _buildDeleteButton(state),
      ],
    );
  }

  Widget _buildNetworkPreview(FormFieldState<XFile?> state) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10.5),
          child: Image.network(
            widget.initialImageUrl!,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildEmptyPlaceholder(),
          ),
        ),
        _buildDeleteButton(state),
      ],
    );
  }

  Widget _buildEmptyPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate_outlined,
          size: 40,
          color: AppTheme.primaryColor,
        ),
        const SizedBox(height: 8),
        Text(
          'Klik untuk unggah foto produk',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppTheme.blackColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'PNG, JPG, atau WEBP',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}