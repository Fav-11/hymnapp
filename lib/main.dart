import 'package:flutter/material.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'hymnscreens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://vcqrzjucroamwkwtqeqi.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZjcXJ6anVjcm9hbXdrd3RxZXFpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTE3MTY5OTUsImV4cCI6MjA2NzI5Mjk5NX0.7fD_nuT7QgTkYP7vHskKvk8QIpQEd2QMzHgYCJLNu5s', // replace with your anon/public key
  );

  runApp(const Hymnapk());
}

class Hymnapk extends StatelessWidget {
  const Hymnapk({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.dark(),
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {'/': (context) => const HomeNew()},
    );
  }
}
