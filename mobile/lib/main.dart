import 'package:flutter/material.dart';
import 'package:mobile/core/supabase/supabase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseBootstrap.initialize();
  runApp(const StoreItApp());
}

final class StoreItApp extends StatelessWidget {
  const StoreItApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Store it',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const StoreItHomePage(),
    );
  }
}

final class StoreItHomePage extends StatelessWidget {
  const StoreItHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Store it'),
      ),
      body: const Center(child: Text('Welcome!')),
    );
  }
}
