import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sleepypos/controllers/product_controller.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
import 'package:sleepypos/widgets/custom_dropdown_menu_item.dart';
import 'package:sleepypos/widgets/custom_image_picker.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/custom_text_field.dart';

class FormProductScreen extends StatefulWidget {
  final String? id;
  const FormProductScreen({super.key, this.id});

  @override
  State<FormProductScreen> createState() => _FormProductScreenState();
}

class _FormProductScreenState extends State<FormProductScreen> {
  Map<String, String> errors = {};

  final List<Map<String, String>> _categoryOptions = [
    {'value': 'makanan', 'label': 'Makanan'},
    {'value': 'minuman', 'label': 'Minuman'},
    {'value': 'pack', 'label': 'Pack'},
  ];

  final List<Map<String, String>> _unitOptions = [
    {'value': 'pcs', 'label': 'pcs'},
    {'value': 'pack', 'label': 'pack'},
  ];

  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _codeController = TextEditingController();
  final _notesController = TextEditingController();
  String? _selectedCategory;
  String? _selectedUnit;

  bool _isSubmitting = false;
  bool _isRemovingImage = false;
  XFile? _selectedImage;
  String? _existingImagePath;
  String? _uploadedPath;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _codeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String? _getError(String field) {
    return errors[field];
  }

  void _clearErrors(String field) {
    if (errors.containsKey(field)) {
      setState(() {
        errors.remove(field);
      });
      _formKey.currentState?.validate();
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.id != null) {
      _getData();
    }
  }

  void _getData() async {
    try {
      final ResponseDto response = await ProductController.getProduct(
        id: widget.id!,
      );

      if (!mounted) return;

      if (response.success) {
        final item = response.data!['items'];
        setState(() {
          _nameController.text = item['name'] ?? '';
          _priceController.text = item['price'].toString();
          _codeController.text = item['code'].toString();
          _notesController.text = item['notes'] ?? '';
          _selectedCategory = item['category'];
          _selectedUnit = item['unit'];

          if (item['images'] != null) {
            _existingImagePath = item['images'];
          }
        });
      } else {
        CustomSnackbar.danger(context, response.message);
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void _onFileChange(XFile? file) {
    setState(() {
      _selectedImage = file;
      if (file != null) {
        _uploadedPath = null;
      }
    });
    if (file != null) {
      _clearErrors("images");
    }
  }

  Future<String?> _uploadImage() async {
    if (_uploadedPath != null) return _uploadedPath;
    if (_selectedImage == null) return null;

    final res = await ProductController.uploadImage(imageFile: _selectedImage!);
    if (res.success) {
      final items = res.data?['items'] as Map<String, dynamic>?;
      _uploadedPath = items?['path'] as String?;
      return _uploadedPath;
    } else {
      throw Exception(res.message);
    }
  }

  Future<void> _handleRemoveImage() async {
    if (_selectedImage != null && _uploadedPath == null) {
      setState(() {
        _selectedImage = null;
      });
      return;
    }

    if (_uploadedPath != null) {
      setState(() => _isRemovingImage = true);
      try {
        final res = await ProductController.removeImage(
          uploadedPath: _uploadedPath!,
        );
        if (!mounted) return;

        if (res.success) {
          setState(() {
            _selectedImage = null;
            _uploadedPath = null;
          });
          CustomSnackbar.success(context, res.message);
        } else {
          CustomSnackbar.danger(context, res.message);
        }
      } finally {
        if (mounted) setState(() => _isRemovingImage = false);
      }
      return;
    }

    if (_existingImagePath != null && widget.id != null) {
      setState(() => _isRemovingImage = true);
      try {
        final res = await ProductController.removeImage(productId: widget.id!);
        if (!mounted) return;

        if (res.success) {
          setState(() {
            _existingImagePath = null;
            _selectedImage = null;
          });
          CustomSnackbar.success(context, res.message);
        } else {
          CustomSnackbar.danger(context, res.message);
        }
      } finally {
        if (mounted) setState(() => _isRemovingImage = false);
      }
    }
  }

  Future<void> _submitData() async {
    if (_isSubmitting || _isRemovingImage) return;

    setState(() {
      errors.clear();
      _isSubmitting = true;
    });

    ResponseDto response = ResponseDto(
      success: false,
      message:
          "Gagal menyimpan data, terjadi kesalahan pada data yang dimasukkan",
    );

    try {
      String? finalImagePath = _existingImagePath;

      if (_selectedImage != null || _uploadedPath != null) {
        finalImagePath = await _uploadImage();
      }

      if (widget.id == null) {
        response = await ProductController.createProduct(
          name: _nameController.text,
          code: _codeController.text,
          price: _priceController.text,
          unit: _selectedUnit ?? '',
          category: _selectedCategory ?? '',
          images: finalImagePath,
          notes: _notesController.text,
        );
      } else {
        response = await ProductController.updateProduct(
          id: widget.id!,
          name: _nameController.text,
          price: _priceController.text,
          unit: _selectedUnit ?? '',
          category: _selectedCategory ?? '',
          images: finalImagePath,
          notes: _notesController.text,
        );
      }

      if (!mounted) return;

      if (response.success) {
        CustomSnackbar.success(context, response.message);
        Navigator.pop(context, true);
      } else {
        setState(() {
          if (response.errors != null) {
            response.errors!.forEach((key, messages) {
              if (messages.isNotEmpty) {
                errors[key] = messages.first;
              }
            });
            CustomSnackbar.danger(
              context,
              "Gagal menyimpan data, terjadi kesalahan pada data yang dimasukkan",
            );
          } else {
            CustomSnackbar.danger(context, response.message);
          }
        });
        _formKey.currentState?.validate();
      }
    } catch (e) {
      debugPrint(e.toString());
      if (mounted) {
        CustomSnackbar.danger(
          context,
          e.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    _submitData();
  }

  void _cancel() {
    setState(() {
      errors.clear();
    });

    Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = _isSubmitting || _isRemovingImage;

    return Form(
      key: _formKey,
      child: Column(
        children: [
          CustomDropdownMenuItem(
            items: _categoryOptions,
            label: "Kategori produk",
            hintText: "Pilih kategori",
            selectedValue: _selectedCategory,
            validator: (_) => _getError("category"),
            onChanged: (value) {
              setState(() {
                _selectedCategory = value;
              });
              _clearErrors("category");
            },
          ),
          const SizedBox(height: 20),
          CustomDropdownMenuItem(
            items: _unitOptions,
            label: "Satuan produk",
            hintText: "Pilih satuan",
            selectedValue: _selectedUnit,
            validator: (_) => _getError("unit"),
            onChanged: (value) {
              setState(() {
                _selectedUnit = value;
              });
              _clearErrors("unit");
            },
          ),
          const SizedBox(height: 20),
          CustomTextField(
            controller: _nameController,
            label: "Nama produk",
            isRequired: false,
            hintText: "Nama produk",
            onChanged: (_) => _clearErrors("name"),
            validator: (_) => _getError("name"),
            keyboardType: TextInputType.name,
          ),
          const SizedBox(height: 20),
          CustomTextField(
            controller: _priceController,
            label: "Harga produk",
            isRequired: false,
            hintText: "Harga produk",
            onChanged: (_) => _clearErrors("price"),
            validator: (_) => _getError("price"),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),
          CustomImagePicker(
            label: "Foto produk",
            isRequired: true,
            onChanged: _onFileChange,
            initialImageUrl: ProductController.resolveImageUrl(
              _existingImagePath,
            ),
            onRemove: _handleRemoveImage,
            isDisabled: isBusy,
            validator: (_) => _getError("images"),
          ),
          const SizedBox(height: 20),
          CustomTextField(
            controller: _notesController,
            label: "Catatan",
            isRequired: false,
            hintText: "Catatan",
            onChanged: (_) => _clearErrors("notes"),
            validator: (_) => _getError("notes"),
            minLines: 1,
            maxLines: 10,
            keyboardType: TextInputType.multiline,
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                flex: 5,
                child: CustomFilledButton(
                  label: _isSubmitting ? "Menyimpan..." : "Simpan produk",
                  onPressed: isBusy ? null : _submit,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 5,
                child: CustomFilledButton(
                  label: "Batalkan",
                  type: ButtonType.bordered,
                  onPressed: isBusy ? null : _cancel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
