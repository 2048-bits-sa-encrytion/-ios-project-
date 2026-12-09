import 'package:flutter/material.dart';

import 'app.dart';
import 'core/providers/app_provider.dart';
import 'core/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = StorageService();
  await storage.init();

  final provider = AppProvider(storage);

  runApp(OsintApp(
    storage: storage,
    provider: provider,
  ));
}
