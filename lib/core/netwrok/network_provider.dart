import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';
import 'dio_client.dart'; // Import your pure class
import 'api_service.dart'; // Import your pure class

part 'network_provider.g.dart';

// This provider creates the Dio instance using your pure DioClient
@riverpod
Dio dio(DioRef ref) {
  return DioClient.getInstance();
}

// This provider creates the ApiService and injects the Dio instance
@riverpod
ApiService apiService(ApiServiceRef ref) {
  final dioInstance = ref.watch(dioProvider);
  return ApiService(dioInstance);
}