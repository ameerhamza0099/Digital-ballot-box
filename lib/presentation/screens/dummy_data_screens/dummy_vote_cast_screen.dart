import 'package:flutter/material.dart';

class DummyVoteCastScreen extends StatefulWidget {
  const DummyVoteCastScreen({super.key});

  @override
  State<DummyVoteCastScreen> createState() => _DummyVoteCastScreenState();
}

class _DummyVoteCastScreenState extends State<DummyVoteCastScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cast Your Vote'),
      ),



    );
  }
}
