import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_controller.dart';

class CatalogCategorySuggestion {
  const CatalogCategorySuggestion({
    required this.title,
    required this.description,
    required this.products,
    required this.icon,
  });

  final String title;
  final String description;
  final List<String> products;
  final IconData icon;
}

const Map<String, List<CatalogCategorySuggestion>> _catalogSuggestions = {
  'brazil-store': [
    CatalogCategorySuggestion(
      title: 'Tech & Gadgets',
      description:
          'Tecnologia moderna para um dia a dia conectado e sustentável.',
      products: [
        'Fones de ouvido sem fio',
        'Carregadores portáteis',
        'Capas de celular inovadoras',
      ],
      icon: Icons.devices_other_outlined,
    ),
    CatalogCategorySuggestion(
      title: 'Produtos Sustentáveis',
      description: 'Pequenas escolhas que fazem a diferença para o planeta.',
      products: [
        'Garrafas reutilizáveis',
        'Canudos de metal',
        'Ecobags e cadernos reciclados',
      ],
      icon: Icons.eco_outlined,
    ),
    CatalogCategorySuggestion(
      title: 'Casa Inteligente',
      description: 'Transforme o lar com automação e bem-estar.',
      products: [
        'Lâmpadas smart eficientes',
        'Sensores de ambiente',
        'Difusores de aroma conectados',
      ],
      icon: Icons.home_outlined,
    ),
    CatalogCategorySuggestion(
      title: 'Fitness & Bem-Estar',
      description: 'Energia e equilíbrio para um estilo de vida ativo.',
      products: [
        'Tapetes de yoga',
        'Suplementos naturais',
        'Relógios fitness multifuncionais',
      ],
      icon: Icons.fitness_center_outlined,
    ),
  ],
  'europe-store': [
    CatalogCategorySuggestion(
      title: 'Decoração Exclusiva',
      description: 'Peças de design para ambientes sofisticados.',
      products: [
        'Velas aromáticas de autor',
        'Vasos de cerâmica artística',
        'Almofadas com estampas exclusivas',
      ],
      icon: Icons.style_outlined,
    ),
    CatalogCategorySuggestion(
      title: 'Acessórios de Moda',
      description: 'Detalhes que elevam qualquer produção.',
      products: [
        'Joias artesanais',
        'Lenços de seda',
        'Óculos de sol arrojados',
      ],
      icon: Icons.checkroom_outlined,
    ),
    CatalogCategorySuggestion(
      title: 'Livros & Arte',
      description: 'Inspiração para mentes criativas e inquietas.',
      products: [
        'Livros sobre criatividade',
        'Sketchbooks premium',
        'Kits de materiais artísticos',
      ],
      icon: Icons.menu_book_outlined,
    ),
    CatalogCategorySuggestion(
      title: 'Beleza Premium',
      description: 'Autocuidado com fragrâncias e cosméticos seletos.',
      products: [
        'Perfumes autorais',
        'Cosméticos naturais de luxo',
        'Kits completos de skincare',
      ],
      icon: Icons.spa_outlined,
    ),
  ],
};

final catalogRecommendationsProvider =
    Provider<List<CatalogCategorySuggestion>>((ref) {
      final clientId = ref.watch(currentClientIdProvider);
      return _catalogSuggestions[clientId] ?? const [];
    });
