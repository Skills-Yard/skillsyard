import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/provider/auth_provider.dart';
import '../data/transaction_api.dart';

final transactionApiProvider =
    Provider<TransactionApi>((ref) => TransactionApi(ref.watch(dioProvider)));
