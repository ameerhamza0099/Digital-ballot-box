import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voting_system/helper/resources/dimension_resources.dart';
import 'package:voting_system/presentation/routes/routes.dart';
import 'package:voting_system/presentation/screens/admin_screens/submitted_elections_screen.dart';

import '../../../blocs/admin_bloc/admin_bloc.dart';
import '../../../helper/extensions/integer_extensions.dart';
import '../../../helper/utils/snack_bar_utils.dart';

class UpcomingElectionsScreen extends StatefulWidget {
  const UpcomingElectionsScreen({super.key});

  @override
  State<UpcomingElectionsScreen> createState() => _UpcomingElectionsScreenState();
}

class _UpcomingElectionsScreenState extends State<UpcomingElectionsScreen> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<AdminBloc>(context).add(FetchUpcomingElectionsEvent());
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
            title: Text('Elections'),
          ),
          body: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Manage Elections', style: TextStyle(color: Colors.black87, fontSize: Dim.D_30)),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Divider(color: Colors.grey, thickness: 2),
                ),
                if (state.status == AdminStatus.electionFetching || state.status == AdminStatus.submittedElectionsFetching)
                  Padding(
                    padding: const EdgeInsets.only(top: 50),
                    child: Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 20),
                          Text('Fetching Elections', style: TextStyle(fontSize: 20)),
                        ],
                      ),
                    ),
                  )
                else if (state.status == AdminStatus.electionFetched && state.elections.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 50),
                    child: Center(child: Text('No Upcoming Elections')),
                  ),
                // else if (state.status == AdminStatus.electionFetched && state.elections.isNotEmpty && state.status == AdminStatus.submittedElectionsFetched)
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: BouncingScrollPhysics(),
                        itemCount: state.elections.length,
                        itemBuilder: (context, index) {
                          // Sort elections by date (latest to oldest)
                          final sortedElections = state.elections..sort((a, b) => b.date.compareTo(a.date));
                          final election = sortedElections[index];
                          String formattedDate = formatDateToString(election.date);


                          bool isElectionExpired() {
                            final now = DateTime.now();
                            return election.date.isBefore(DateTime(now.year, now.month, now.day));
                          }

                          return InkWell(
                            onTap: () {
                              if (!isElectionExpired()) {
                                Navigator.pushNamed(context, AppRoutes.ON_ELECTION_DETAILS_SCREEN, arguments: election)
                                    .then((value) {
                                  BlocProvider.of<AdminBloc>(context).add(FetchUpcomingElectionsEvent());
                                  BlocProvider.of<AdminBloc>(context).add(FetchAllSubmittedElections());
                                });
                              } else {
                                // Find the corresponding submitted election
                                final submittedElection = submittedElections.firstWhere(
                                      (submitted) => submitted.electionId == election.electionId,
                                );

                                if (submittedElection != null) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ElectionDetailPage(election: submittedElection),
                                    ),
                                  ).then((value) {
                                    BlocProvider.of<AdminBloc>(context).add(FetchUpcomingElectionsEvent());
                                    BlocProvider.of<AdminBloc>(context).add(FetchAllSubmittedElections());
                                  });
                                } else {
                                  // Handle the case where no matching submitted election is found

                                  CustomSnackBar.show(
                                    context,
                                    message: 'No details available for this expired election.',
                                    backgroundColor: Colors.redAccent,
                                  );

                                  // ScaffoldMessenger.of(context).showSnackBar(
                                  //   SnackBar(content: Text('No details available for this expired election.')),
                                  // );
                                }
                              }
                            },
                            child: Card(
                              color: isElectionExpired() ? Colors.blueGrey : Colors.deepPurple.shade300,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: Dim.D_20, vertical: Dim.D_10),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      election.title,
                                      style: const TextStyle(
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
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),

                                    isElectionExpired() ? const Text(
                                      'EXPIRED',
                                      style: TextStyle(
                                        fontSize: 25,
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ): SizedBox.shrink(),

                                    _buildElectionInfoRow('Date :', formattedDate),
                                    _buildElectionInfoRow('Number of Candidates :', election.candidates.length.toString()),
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
