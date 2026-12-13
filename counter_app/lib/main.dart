import 'package:counter_app/change_notifier.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => CounterNotifier(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final countNotifier = context.watch<CounterNotifier>();

    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: Scaffold(
        body: Center(child: Column(
          children: [
            Text(countNotifier.counter.toString()),
            ElevatedButton(onPressed: () => context.read<CounterNotifier>().increase(), child: Text("Increase"))
          ],
        )),
      ),
    );
  }
}
