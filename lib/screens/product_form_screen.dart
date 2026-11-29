
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _categoryController;
  late final TextEditingController _imageController;

  bool _isSaving = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;

    _nameController = TextEditingController(text: product?.name ?? '');
    _descriptionController =
        TextEditingController(text: product?.description ?? '');
    _priceController = TextEditingController(
      text: product == null ? '' : product.price.toString(),
    );
    _stockController = TextEditingController(
      text: product == null ? '' : product.stock.toString(),
    );
    _categoryController =
        TextEditingController(text: product?.category ?? '');
    _imageController =
        TextEditingController(text: product?.imageUrl ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _categoryController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final product = Product(
        id: widget.product?.id,
        apiId: widget.product?.apiId,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        stock: int.parse(_stockController.text.trim()),
        category: _categoryController.text.trim(),
        imageUrl: _imageController.text.trim().isEmpty
            ? null
            : _imageController.text.trim(),
      );

      if (_isEditing) {
        await DatabaseHelper.instance.updateProduct(product);
      } else {
        await DatabaseHelper.instance.insertProduct(product);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Producto actualizado correctamente'
                : 'Producto registrado correctamente',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar el producto: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio';
    }
    return null;
  }

  String? _priceValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingresa el precio';
    }
    final price = double.tryParse(value.trim());
    if (price == null || price <= 0) {
      return 'Ingresa un precio válido mayor que cero';
    }
    return null;
  }

  String? _stockValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingresa el stock';
    }
    final stock = int.tryParse(value.trim());
    if (stock == null || stock < 0) {
      return 'Ingresa una cantidad entera válida';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing ? 'Editar producto' : 'Nuevo producto',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            Text(
              _isEditing ? 'ACTUALIZAR INFORMACIÓN' : 'REGISTRO DE INVENTARIO',
              style: const TextStyle(
                color: AppTheme.muted,
                fontSize: 9,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          children: [
            _buildIntro(),
            const SizedBox(height: 24),
            _sectionTitle(Icons.info_outline, 'Información general'),
            const SizedBox(height: 13),
            _field(
              controller: _nameController,
              label: 'Nombre del producto',
              hint: 'Ej. Audífonos inalámbricos',
              icon: Icons.shopping_bag_outlined,
              validator: _requiredValidator,
            ),
            const SizedBox(height: 13),
            _field(
              controller: _categoryController,
              label: 'Categoría',
              hint: 'Ej. Tecnología',
              icon: Icons.category_outlined,
              validator: _requiredValidator,
            ),
            const SizedBox(height: 13),
            _field(
              controller: _descriptionController,
              label: 'Descripción',
              hint: 'Describe brevemente el producto',
              icon: Icons.notes_rounded,
              maxLines: 3,
              validator: _requiredValidator,
            ),
            const SizedBox(height: 25),
            _sectionTitle(Icons.payments_outlined, 'Precio y existencias'),
            const SizedBox(height: 13),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _field(
                    controller: _priceController,
                    label: 'Precio (S/)',
                    hint: '0.00',
                    icon: Icons.attach_money_rounded,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: _priceValidator,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _field(
                    controller: _stockController,
                    label: 'Stock',
                    hint: '0',
                    icon: Icons.inventory_2_outlined,
                    keyboardType: TextInputType.number,
                    validator: _stockValidator,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            _sectionTitle(Icons.image_outlined, 'Imagen del producto'),
            const SizedBox(height: 13),
            _field(
              controller: _imageController,
              label: 'URL de imagen (opcional)',
              hint: 'https://...',
              icon: Icons.link_rounded,
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveProduct,
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(_isEditing
                              ? Icons.save_outlined
                              : Icons.add_rounded),
                          const SizedBox(width: 9),
                          Text(
                            _isEditing
                                ? 'Guardar cambios'
                                : 'Registrar producto',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'PRODUCT MANAGER  •  INVENTORY SYSTEM',
                style: TextStyle(
                  color: AppTheme.muted.withValues(alpha: 0.65),
                  fontSize: 9,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntro() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF292044), Color(0xFF171827)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.purple.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: AppTheme.purple.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              _isEditing ? Icons.edit_rounded : Icons.add_box_rounded,
              color: AppTheme.purpleLight,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing ? 'Actualiza tu producto' : 'Añade al inventario',
                  style: const TextStyle(
                    color: AppTheme.text,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Completa los datos para mantener tu catálogo organizado.',
                  style: TextStyle(
                    color: AppTheme.muted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.purpleLight, size: 19),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.text,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: AppTheme.text, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.muted, size: 19),
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }
}
