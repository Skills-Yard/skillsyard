import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../data/auth_api.dart';

final dioProvider = Provider<Dio>((ref) => ApiClient.instance);

final authApiProvider = Provider<AuthApi>((ref) => AuthApi(ref.watch(dioProvider)));
