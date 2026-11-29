
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import 'product_form_screen.dart';
import 'products_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final products = await DatabaseHelper.instance.getAllProducts();
      if (!mounted) return;

      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  int get _totalStock =>
      _products.fold(0, (sum, product) => sum + product.stock);

  double get _inventoryValue => _products.fold(
        0,
        (sum, product) => sum + product.price * product.stock,
      );

  int get _lowStock => _products.where((p) => p.stock <= 5).length;

  Future<void> _openProductForm() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProductFormScreen()),
    );

    if (result == true) _loadProducts();
  }

  Future<void> _openCatalog() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProductsScreen()),
    );
    _loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.purpleLight,
          onRefresh: _loadProducts,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildTopBar(),
                    const SizedBox(height: 30),
                    _buildWelcome(),
                    const SizedBox(height: 24),
                    _buildInventoryCard(),
                    const SizedBox(height: 22),
                    _buildStats(),
                    const SizedBox(height: 30),
                    _buildSectionHeader(
                      'Productos recientes',
                      'Neo Purple collection',
                      onTap: _openCatalog,
                    ),
                    const SizedBox(height: 15),
                    _buildRecentProducts(),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openProductForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nuevo producto'),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.purple, AppTheme.magenta],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.shopping_bag_rounded,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PRODUCT MANAGER',
              style: TextStyle(
                color: AppTheme.text,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.3,
                fontSize: 14,
              ),
            ),
            Text(
              'CONTROL CENTER',
              style: TextStyle(
                color: AppTheme.muted,
                fontSize: 10,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppTheme.border),
          ),
          child: const Icon(
            Icons.grid_view_rounded,
            color: AppTheme.purpleLight,
          ),
        ),
      ],
    );
  }

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TU INVENTARIO,',
          style: TextStyle(
            color: AppTheme.muted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.5,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'bajo control.',
          style: TextStyle(
            color: AppTheme.text,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Administra tus productos desde un solo lugar.',
          style: TextStyle(
            color: AppTheme.muted.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildInventoryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF282044),
            Color(0xFF171827),
            Color(0xFF11131F),
          ],
        ),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: AppTheme.purple.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                color: AppTheme.purpleLight,
                size: 19,
              ),
              SizedBox(width: 8),
              Text(
                'VALOR DEL INVENTARIO',
                style: TextStyle(
                  color: AppTheme.purpleLight,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            'S/ ${_inventoryValue.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 31,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 17),
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.10),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                size: 16,
                color: AppTheme.muted,
              ),
              const SizedBox(width: 7),
              Text(
                '${_products.length} productos registrados',
                style: const TextStyle(
                  color: AppTheme.muted,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.trending_up,
                size: 17,
                color: AppTheme.green,
              ),
              const Text(
                ' Inventario',
                style: TextStyle(
                  color: AppTheme.green,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            icon: Icons.inventory_2_outlined,
            label: 'PRODUCTOS',
            value: '${_products.length}',
            color: AppTheme.purpleLight,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: _statCard(
            icon: Icons.layers_outlined,
            label: 'UNIDADES',
            value: '$_totalStock',
            color: AppTheme.green,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: _statCard(
            icon: Icons.warning_amber_rounded,
            label: 'STOCK BAJO',
            value: '$_lowStock',
            color: AppTheme.orange,
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 11,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.text,
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.muted,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppTheme.text,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle.toUpperCase(),
                style: const TextStyle(
                  color: AppTheme.muted,
                  fontSize: 9,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (onTap != null)
          TextButton(
            onPressed: onTap,
            child: const Text(
              'Ver catálogo  →',
              style: TextStyle(
                color: AppTheme.purpleLight,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRecentProducts() {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(25),
          child: CircularProgressIndicator(
            color: AppTheme.purple,
          ),
        ),
      );
    }

    if (_products.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: const Color(0xFF171426),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.purple.withValues(alpha: 0.25),
          ),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.auto_awesome,
              color: AppTheme.purpleLight,
              size: 30,
            ),
            SizedBox(height: 10),
            Text(
              'Tu colección comienza aquí',
              style: TextStyle(
                color: AppTheme.text,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Agrega tu primer producto para verlo aparecer.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.muted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: _products.take(4).map(_recentProductCard).toList(),
    );
  }

  Widget _recentProductCard(Product product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF211A35),
            Color(0xFF171626),
          ],
        ),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: AppTheme.purple.withValues(alpha: 0.28),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.purple.withValues(alpha: 0.07),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 57,
            height: 57,
            decoration: BoxDecoration(
              color: const Color(0xFF30234C),
              borderRadius: BorderRadius.circular(13),
            ),
            clipBehavior: Clip.antiAlias,
            child: product.imageUrl != null &&
                    product.imageUrl!.isNotEmpty
                ? Image.network(
                    product.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.devices_other_rounded,
                      color: AppTheme.purpleLight,
                    ),
                  )
                : const Icon(
                    Icons.devices_other_rounded,
                    color: AppTheme.purpleLight,
                  ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.category.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.purpleLight,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Stock: ${product.stock}',
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'S/ ${product.price.toStringAsFixed(2)}',
            style: const TextStyle(
              color: AppTheme.purpleLight,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
