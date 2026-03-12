import 'package:flutter/material.dart';
import 'package:voting_system/helper/resources/dimension_resources.dart';

import '../../routes/routes.dart';
import '../../widgets/election_card.dart';
import 'add_election_screen.dart';

class ElectionsScreen extends StatefulWidget {
  const ElectionsScreen({super.key});

  @override
  State<ElectionsScreen> createState() => _ElectionsScreenState();
}

class _ElectionsScreenState extends State<ElectionsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(
            color: Colors.white
        ),
        title: Text('Upcoming Elections'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: 10,
                  itemBuilder: (context, index){
                  return ElectionCard(index: index);

              }),
            )
          ],
        ),
      ),
      // floatingActionButton: FloatingActionButton(
      //   backgroundColor: Colors.deepPurple.shade600,
      //   child: Icon(Icons.add_card, color: Colors.white,),
      //   onPressed: () {
      //     Navigator.push(context, MaterialPageRoute(builder: (context)=>AddElectionScreen()));
      //   },
      //
      // ),
    );
  }
}
