import 'package:flutter/material.dart';
import 'package:voting_system/helper/resources/dimension_resources.dart';

class ElectionCard extends StatelessWidget {
  final int index; // Index of the election (for demonstration)

  ElectionCard({required this.index});

  @override
  Widget build(BuildContext context) {
    // Dummy data for demonstration
    String electionTitle = 'Election Title ${index + 1}';
    String electionType = 'Proctor Election';
    String electionDate = 'April 25, 2024';
    String electionTime = '10:00 AM - 5:00 PM';
    int numberOfCandidates = 10;
    String location = 'University Hall';

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Dim.D_20, vertical: Dim.D_10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              electionTitle,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            SizedBox(height: 15),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: AssetImage('assets/images/university_logo.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              title: Text(
                electionType,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 10),
            _buildElectionInfoRow('Date', electionDate),
            _buildElectionInfoRow('Time', electionTime),
            _buildElectionInfoRow('Number of Candidates', numberOfCandidates.toString()),
            _buildElectionInfoRow('Location', location),
            // Add more fields as needed
          ],
        ),
      ),
    );
  }

  Widget _buildElectionInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
