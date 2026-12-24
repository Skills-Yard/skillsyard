import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/catalog_api.dart';

final catalogProvider = FutureProvider<Catalog>((ref) => CatalogApi.fetchCatalog());
