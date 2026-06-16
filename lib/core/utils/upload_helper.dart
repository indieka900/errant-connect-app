import 'dart:io';

import 'package:dio/dio.dart';
import 'package:errantconnect_mobile/core/errors/app_exception.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/shared_remote_datasource.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<String> uploadPrivateFile(WidgetRef ref, File file) async {
  final ds = ref.read(sharedRemoteDatasourceProvider);
  final formData = FormData.fromMap({
    'file': await MultipartFile.fromFile(file.path,
        filename: file.path.split(Platform.pathSeparator).last),
    'visibility': 'PRIVATE',
  });
  final result = await ds.uploadFile(formData);
  final url = result['url'] as String?;
  if (url == null || url.isEmpty) {
    throw AppException('Upload failed');
  }
  return url;
}
