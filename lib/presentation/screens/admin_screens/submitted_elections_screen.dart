import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voting_system/dataProvider/models/submitted_elections_model.dart';

import '../../../blocs/admin_bloc/admin_bloc.dart';
import '../../../dataProvider/models/election_model.dart';
import '../../../helper/extensions/integer_extensions.dart';
import '../../../helper/resources/dimension_resources.dart';
import '../../routes/routes.dart';


class SubmittedElectionsScreen extends StatefulWidget {
  const SubmittedElectionsScreen({super.key});

  @override
  State<SubmittedElectionsScreen> createState() =>
      _SubmittedElectionsScreenState();
}

class _SubmittedElectionsScreenState extends State<SubmittedElectionsScreen> {


  @override
  void initState() {
    super.initState();
    BlocProvider.of<AdminBloc>(context).add(FetchAllSubmittedElections());
  }


  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminBloc, AdminState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {

        final submittedElections = state.submittedElections;

        return Scaffold(
          appBar: AppBar(
            title: Text('Submitted Elections'),
          ),
          body: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('View Election Results', style: TextStyle(color: Colors.black87, fontSize: Dim.D_30)),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Divider(color: Colors.grey, thickness: 2),
                ),
                if (state.status == AdminStatus.submittedElectionsFetching)
                  Padding(
                    padding: const EdgeInsets.only(top: 50),
                    child: Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 20),
                          Text('Fetching Submitted Elections', style: TextStyle(fontSize: 20)),
                        ],
                      ),
                    ),
                  )
                else if (state.status == AdminStatus.submittedElectionsFetched && state.submittedElections.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 50),
                    child: Center(child: Text('No Elections Submitted')),
                  )
                else if (state.status == AdminStatus.submittedElectionsFetched && state.submittedElections.isNotEmpty)
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: BouncingScrollPhysics(),
                        itemCount: state.submittedElections.length,
                        itemBuilder: (context, index) {

                          final sortedElections = state.submittedElections..sort((a, b) => b.date.compareTo(a.date));
                          final election = sortedElections[index];

                          // final election = state.submittedElections[index];
                          String formattedDate = formatDateToString(election.date);

                          return InkWell(
                            onTap: () {

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ElectionDetailPage(election: election),
                                ),
                              ).then((value) {
                                BlocProvider.of<AdminBloc>(context).add(FetchAllSubmittedElections());
                              });


                            },
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: Dim.D_20, vertical: Dim.D_10),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      election.title,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 25,
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Type:   ${election.type}',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 10),

                                    _buildElectionInfoRow('Date :', formattedDate),
                                    _buildElectionInfoRow('Number of Candidates :', election.candidates.length.toString()),
                                    _buildElectionInfoRow('Total Votes :', election.voters.length.toString()),

                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildElectionInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.black,
              fontSize: 18,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

}


class ElectionDetailPage extends StatelessWidget {
  final SubmittedElectionModel election;

  const ElectionDetailPage({Key? key, required this.election}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final highestVotedCandidates = _getHighestVotedCandidates(election);
    final isTie = highestVotedCandidates.length > 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(election.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(election.title, style: TextStyle(color: Colors.black87, fontSize: Dim.D_30)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(election.type, style: TextStyle(color: Colors.grey, fontSize: Dim.D_20)),
                Text(formatDateToString(election.date), style: TextStyle(color: Colors.grey, fontSize: Dim.D_20)),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Divider(color: Colors.grey, thickness: 1),
            ),
            Text('Election Winner:', style: TextStyle(color: Colors.grey, fontSize: Dim.D_20)),
            if (isTie)
              Text('Tie between:', style: TextStyle(color: Colors.red, fontSize: Dim.D_20)),
            ...highestVotedCandidates.map((candidate) => _buildCandidateCard(candidate, election, isWinner: true)),
            Text('Candidates:', style: TextStyle(color: Colors.grey, fontSize: Dim.D_20)),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                physics: BouncingScrollPhysics(),
                itemCount: election.candidates.length,
                itemBuilder: (context, index) {
                  final candidate = election.candidates[index];
                  final isWinner = highestVotedCandidates.contains(candidate);
                  return _buildCandidateCard(candidate, election, isWinner: isWinner);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCandidateCard(CandidateModel candidate, SubmittedElectionModel election, {bool isWinner = false}) {
    final imagePath = candidate.image?.path;
    final votes = election.voteCounts[candidate.candidateId] ?? 0;

    return Card(
      color: isWinner ? Colors.green : Colors.deepPurple.shade300,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Dim.D_10),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: candidate.image != null
              ? ClipOval(
            child: CachedNetworkImage(
              imageUrl: imagePath ?? '',
              imageBuilder: (context, imageProvider) => Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: imageProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              placeholder: (context, url) => CircularProgressIndicator(),
              errorWidget: (context, url, error) => Icon(Icons.error),
            ),
          )
              : Container(
            width: Dim.D_50,
            height: Dim.D_50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white),
            ),
            child: ClipOval(
              child: Center(
                child: Icon(Icons.person, size: 30, color: Colors.white),
              ),
            ),
          ),
          title: Text(
            candidate.name,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: Dim.D_25),
          ),
          subtitle: Text(
            '${candidate.party} - ${candidate.designation}\nTotal Votes: $votes',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: Dim.D_20),
          ),
        ),
      ),
    );
  }

  List<CandidateModel> _getHighestVotedCandidates(SubmittedElectionModel election) {
    int highestVotes = -1;
    List<CandidateModel> highestVotedCandidates = [];

    election.voteCounts.forEach((candidateId, votes) {
      if (votes > highestVotes) {
        highestVotes = votes;
        highestVotedCandidates = [election.candidates.firstWhere((candidate) => candidate.candidateId == candidateId)];
      } else if (votes == highestVotes) {
        highestVotedCandidates.add(election.candidates.firstWhere((candidate) => candidate.candidateId == candidateId));
      }
    });

    return highestVotedCandidates;
  }
}


// class ElectionDetailPage extends StatelessWidget {
//   final SubmittedElectionModel election;
//
//   const ElectionDetailPage({Key? key, required this.election}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final highestVotedCandidates = _getHighestVotedCandidates(election);
//     final isTie = highestVotedCandidates.length > 1;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(election.title),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(election.title, style: TextStyle(color: Colors.black87, fontSize: Dim.D_30)),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(election.type, style: TextStyle(color: Colors.grey, fontSize: Dim.D_20)),
//                 Text(formatDateToString(election.date), style: TextStyle(color: Colors.grey, fontSize: Dim.D_20)),
//               ],
//             ),
//             Padding(
//               padding: EdgeInsets.symmetric(vertical: 4),
//               child: Divider(color: Colors.grey, thickness: 1),
//             ),
//             Text('Election Winner:', style: TextStyle(color: Colors.grey, fontSize: Dim.D_20)),
//             if (isTie)
//               Text('Tie between:', style: TextStyle(color: Colors.red, fontSize: Dim.D_20)),
//             ...highestVotedCandidates.map((candidate) => _buildCandidateCard(candidate, election)),
//             Text('Candidates:', style: TextStyle(color: Colors.grey, fontSize: Dim.D_20)),
//             Expanded(
//               child: ListView.builder(
//                 shrinkWrap: true,
//                 physics: BouncingScrollPhysics(),
//                 itemCount: election.candidates.length,
//                 itemBuilder: (context, index) {
//                   final candidate = election.candidates[index];
//                   return _buildCandidateCard(candidate, election);
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildCandidateCard(CandidateModel candidate, SubmittedElectionModel election) {
//     final imagePath = candidate.image?.path;
//     final votes = election.voteCounts[candidate.candidateId] ?? 0;
//
//     return Card(
//
//       child: Padding(
//         padding: const EdgeInsets.all(15),
//         child: ListTile(
//           contentPadding: EdgeInsets.zero,
//           leading: candidate.image != null
//               ? ClipOval(
//             child: CachedNetworkImage(
//               imageUrl: imagePath ?? '',
//               imageBuilder: (context, imageProvider) => Container(
//                 width: 60,
//                 height: 60,
//                 decoration: BoxDecoration(
//                   image: DecorationImage(
//                     image: imageProvider,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//               placeholder: (context, url) => CircularProgressIndicator(),
//               errorWidget: (context, url, error) => Icon(Icons.error),
//             ),
//           )
//               : Container(
//             width: Dim.D_50,
//             height: Dim.D_50,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.white),
//             ),
//             child: ClipOval(
//               child: Center(
//                 child: Icon(Icons.person, size: 30, color: Colors.white),
//               ),
//             ),
//           ),
//           title: Text(
//             candidate.name,
//             style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: Dim.D_25),
//           ),
//           subtitle: Text(
//             '${candidate.party} - ${candidate.designation}\nTotal Votes: $votes',
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//             style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: Dim.D_20),
//           ),
//         ),
//       ),
//     );
//   }
//
//   List<CandidateModel> _getHighestVotedCandidates(SubmittedElectionModel election) {
//     int highestVotes = -1;
//     List<CandidateModel> highestVotedCandidates = [];
//
//     election.voteCounts.forEach((candidateId, votes) {
//       if (votes > highestVotes) {
//         highestVotes = votes;
//         highestVotedCandidates = [election.candidates.firstWhere((candidate) => candidate.candidateId == candidateId)];
//       } else if (votes == highestVotes) {
//         highestVotedCandidates.add(election.candidates.firstWhere((candidate) => candidate.candidateId == candidateId));
//       }
//     });
//
//     return highestVotedCandidates;
//   }
// }


