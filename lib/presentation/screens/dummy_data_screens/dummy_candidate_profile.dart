import 'package:flutter/material.dart';

import '../../../helper/resources/dimension_resources.dart';

class DummyCandidateProfile extends StatefulWidget {
  const DummyCandidateProfile({super.key});

  @override
  State<DummyCandidateProfile> createState() => _DummyCandidateProfileState();
}

class _DummyCandidateProfileState extends State<DummyCandidateProfile> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Candidate Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(Dim.D_20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,

          children: [
            Center(
              child: Container(
                height: Dim.D_120,
                width: Dim.D_120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: AssetImage('assets/images/man.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            SizedBox(height: Dim.D_20),
            Text(
              'Name: Ahmad',
              style: TextStyle(fontSize: 18),
            ),
            Text(
              'Department: BS Computer Science',
              style: TextStyle(fontSize: 18),
            ),

            // Add more profile information as needed
          ],
        ),
      ),
    );
  }
}
