import 'package:flutter/material.dart';

class FakeRepo extends StatefulWidget {
  const FakeRepo({super.key});

  @override
  State<FakeRepo> createState() => _FakeRepoState();
}

class _FakeRepoState extends State<FakeRepo> {
  List<String>? _names;
  Object? _error;
  bool _loading = false;
  int count = 0;

  @override
  void initState() {
    _load();
    super.initState();
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      _loading = true;
    });

    await Future.delayed(Duration(seconds: 3));
    if (count % 4 == 0) {
      _names = ["Islam", "Baha", "Muha"];
    } else {
      setState(() {
        _error = Object();
        _names = null;
      });
    }
    _loading = false;
    setState(() {
      count++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return Center(child: Text("Loading..."));
    if (_error != null) {
      return Center(
        child: Column(
          children: [
            Text("Error"),
            ElevatedButton(onPressed: () {}, child: Text("Retry")),
          ],
        ),
      );
    }
    return ListView.builder(
      itemBuilder: (context, index) {
        ListTile(title: Text(_names![index]));
      },
      itemCount: _names?.length,
    );
  }
}
