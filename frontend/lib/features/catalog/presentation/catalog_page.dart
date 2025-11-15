import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_controller.dart';
import '../application/catalog_controller.dart';
import '../application/catalog_state.dart';
import '../domain/supplier_options.dart';

class CatalogPage extends ConsumerStatefulWidget {
  const CatalogPage({super.key});

  @override
  ConsumerState<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends ConsumerState<CatalogPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final catalogState = ref.watch(catalogControllerProvider);
    final catalogNotifier = ref.read(catalogControllerProvider.notifier);
    final currentClientId = ref.watch(currentClientIdProvider);
    final userName = authState.session?.user.name ?? '';
    // final recommendations = ref.watch(catalogRecommendationsProvider);
    ref.watch(supplierOptionsProvider);

    ref.listen<CatalogState>(catalogControllerProvider, (previous, next) {
      if (previous?.filters.searchTerm != next.filters.searchTerm &&
          _searchController.text != next.filters.searchTerm) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _searchController.text = next.filters.searchTerm;
        });
      }
    });

    Widget buildGrid() {
      if (catalogState.isLoading && catalogState.products.isEmpty) {
        return Center(
          child: CircularProgressIndicator(color: theme.colorScheme.primary),
        );
      }

      if (catalogState.hasError) {
        return Center(
          child: Text(
            catalogState.errorMessage ?? 'Erro ao carregar produtos.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        );
      }

      if (catalogState.products.isEmpty) {
        return RefreshIndicator(
          onRefresh: catalogNotifier.refresh,
          child: ListView(
            children: const [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: Text(
                    'Nenhum produto encontrado para os filtros aplicados.',
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: catalogNotifier.refresh,
        child: GridView.builder(
          padding: const EdgeInsets.only(top: 8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.85,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: catalogState.products.length,
          itemBuilder: (context, index) {
            final product = catalogState.products[index];
            return DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: theme.colorScheme.primary.withValues(
                        alpha: 0.1,
                      ),
                      child: Icon(
                        Icons.shopping_bag,
                        color: theme.colorScheme.primary,
                        size: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 10,
                        color: Colors.black54,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Fornecedor: ${product.supplier}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 9,
                        color: Colors.black54,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (product.hasDiscount &&
                        product.originalPrice != null) ...[
                      Text(
                        'R\$ ${product.originalPrice!.toStringAsFixed(2)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: Colors.black54,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            'R\$ ${product.finalPrice?.toStringAsFixed(2) ?? product.price.toStringAsFixed(2)}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              product.originalPrice != null &&
                                      product.originalPrice! > 0
                                  ? '-${((product.discount ?? 0) / product.originalPrice! * 100).toStringAsFixed(0)}%'
                                  : '-5%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else
                      Text(
                        'R\$ ${product.price.toStringAsFixed(2)}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    final headerPalette = _HeaderPalette.forClient(currentClientId);

    // Formata o título do cliente
    String formatClientTitle(String clientId) {
      if (clientId == 'europe-store') {
        return 'Europe Store';
      } else if (clientId == 'brazil-store') {
        return 'Brazil Store';
      }
      // Fallback: capitaliza e remove hífens
      return clientId
          .split('-')
          .map(
            (word) => word.isEmpty
                ? ''
                : word[0].toUpperCase() + word.substring(1).toLowerCase(),
          )
          .join(' ');
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _CustomAppBar(
        title: 'Catálogo ${formatClientTitle(currentClientId)}',
        headerPalette: headerPalette,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: authState.isLoading
                ? null
                : () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (userName.isNotEmpty) ...[
              Text(
                'Olá, $userName',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
            ],
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.black87),
                    decoration: InputDecoration(
                      labelText: 'Buscar produtos',
                      labelStyle: TextStyle(
                        color: theme.colorScheme.primary.withValues(alpha: 0.7),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: Icon(
                        Icons.search,
                        color: theme.colorScheme.primary.withValues(alpha: 0.6),
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              onPressed: () {
                                FocusScope.of(context).unfocus();
                                _searchController.clear();
                                catalogNotifier.updateSearch('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.2,
                          ),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.2,
                          ),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary,
                          width: 2,
                        ),
                      ),
                    ),
                    textInputAction: TextInputAction.search,
                    onSubmitted: (value) {
                      FocusScope.of(context).unfocus();
                      catalogNotifier.updateSearch(value);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (catalogState.isLoading && catalogState.products.isNotEmpty)
              const LinearProgressIndicator(),
            if (!catalogState.isLoading || catalogState.products.isNotEmpty)
              Text(
                'Produtos (${catalogState.total})',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'Filtre produtos por nome ou fornecedor. Os resultados são específicos do cliente atual.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Expanded(child: buildGrid()),
          ],
        ),
      ),
    );
  }
}

class _HeaderPalette {
  const _HeaderPalette({
    required this.topGradient,
    required this.bottomGradient,
    required this.titleColor,
  });

  final List<Color> topGradient;
  final List<Color> bottomGradient;
  final Color titleColor;

  static _HeaderPalette forClient(String clientId) {
    switch (clientId) {
      case 'brazil-store':
        return const _HeaderPalette(
          topGradient: [
            Color(0xFF0F9D58),
            Color(0xFF34A853),
            Color(0xFF43A047),
            Color(0xFF66BB6A),
          ],
          bottomGradient: [
            Color(0xFF66BB6A),
            Color(0xFFA5D6A7),
            Color(0xFFE8F5E9),
            Colors.white,
          ],
          titleColor: Colors.white,
        );
      case 'europe-store':
        return const _HeaderPalette(
          topGradient: [
            Color(0xFF7C3AED),
            Color(0xFF8B5CF6),
            Color(0xFF6D28D9),
            Color(0xFF5B21B6),
          ],
          bottomGradient: [
            Color(0xFF8B5CF6),
            Color(0xFFA78BFA),
            Color(0xFFC4B5FD),
            Colors.white,
          ],
          titleColor: Colors.white,
        );
      default:
        return const _HeaderPalette(
          topGradient: [
            Color(0xFF0F9D58),
            Color(0xFF34A853),
            Color(0xFF43A047),
            Color(0xFF66BB6A),
          ],
          bottomGradient: [
            Color(0xFF0F9D58),
            Color(0xFF34A853),
            Color(0xFF43A047),
            Color(0xFF66BB6A),
          ],
          titleColor: Colors.white,
        );
    }
  }
}

class _CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _CustomAppBar({
    required this.title,
    required this.headerPalette,
    this.actions,
  });

  final String title;
  final _HeaderPalette headerPalette;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 100);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ClipPath(
            clipper: _HeaderTopWaveClipper(),
            child: Container(
              height: preferredSize.height,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: headerPalette.topGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: const [0.0, 0.3, 0.6, 1.0],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: preferredSize.height - 80,
          left: 0,
          right: 0,
          child: ClipPath(
            clipper: _HeaderBottomWaveClipper(),
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: headerPalette.bottomGradient,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.3, 0.6, 1.0],
                ),
              ),
            ),
          ),
        ),
        Container(
          height: preferredSize.height,
          padding: const EdgeInsets.only(top: 20),
          child: AppBar(
            title: Text(
              title,
              style: TextStyle(
                color: headerPalette.titleColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: headerPalette.titleColor),
            actions: actions,
          ),
        ),
      ],
    );
  }
}

class _HeaderTopWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height - 80,
      size.width * 0.5,
      size.height - 50,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height - 20,
      size.width,
      size.height - 60,
    );
    path.lineTo(size.width, 0);
    return path..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _HeaderBottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..moveTo(0, 20);
    path.quadraticBezierTo(size.width * 0.25, 0, size.width * 0.5, 15);
    path.quadraticBezierTo(size.width * 0.75, 35, size.width, 10);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    return path..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
