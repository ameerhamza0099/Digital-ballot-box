import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voting_system/helper/resources/dimension_resources.dart';
import 'package:voting_system/presentation/routes/routes.dart';
import 'package:voting_system/presentation/screens/dummy_data_screens/dummy_election_detail_screen.dart';
import 'package:voting_system/presentation/screens/voter_screens/voter_profile_screen.dart';
import 'package:voting_system/presentation/widgets/custom_progress_hud.dart';

import '../../../blocs/voter_bloc/voter_bloc.dart';
import '../../../helper/extensions/integer_extensions.dart';

class VoterHomeScreen extends StatefulWidget {
  const VoterHomeScreen({Key? key}) : super(key: key);

  @override
  _VoterHomeScreenState createState() => _VoterHomeScreenState();
}

class _VoterHomeScreenState extends State<VoterHomeScreen> {

  @override
  void initState(){
    super.initState();
    refreshEvents();

  }


  refreshEvents(){
    BlocProvider.of<VoterBloc>(context).add(FetchVoterProfileDataEvent());
    BlocProvider.of<VoterBloc>(context).add(FetchElectionsEvent());
  }

  @override
  Widget build(BuildContext context) {

    final screenWidth = MediaQuery.of(context).size.width;

    return BlocConsumer<VoterBloc, VoterState>(
      listener: (context, state) {
        if(state.status == VoterStatus.loggedOut){
          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.ON_LOGIN_SCREEN, (route) => false);
        }
      },
      builder: (context, state) {

        final voterProfile = state.voterProfile;

        return Scaffold(
          appBar: AppBar(
            iconTheme: IconThemeData(color: Colors.white),
            leading: InkWell(
              onTap: (){
                Navigator.pushNamed(context, AppRoutes.ON_VOTER_PROFILE_SCREEN).then((value) {
                  refreshEvents();
                });

              },
              child: Icon(Icons.person),
            ),
            title: Text('Voter Home Screen'),
            actions: [
              InkWell(
                onTap: (){
                  BlocProvider.of<VoterBloc>(context).add(LogoutVoterEvent());
                },
                child: Icon(
                  Icons.logout_rounded, color: Colors.white,
                ),
              )
            ],
          ),
          body: CustomProgressHUD(
            inAsyncCall: state.status == VoterStatus.voterProfileLoading ,
            child: Padding(
              padding: EdgeInsets.all(Dim.D_20),
              child: Column(
                children: [
                  Text('Welcome ${voterProfile?.name ?? 'Voter'}',style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  ),

                  InkWell(
                    onTap: (){

                      Navigator.pushNamed(context, AppRoutes.ON_SUBMITTED_ELECTIONS_SCREEN);

                      // Navigator.push(context, MaterialPageRoute(builder: (context)=>ElectionsScreen()));

                    },
                    child: Container(
                      height: screenWidth*0.3,
                      width: screenWidth*0.9,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Dim.D_10),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.deepPurple.shade600,
                            Colors.blueAccent,
                          ],
                        ),
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                // width: double.infinity,
                                height: screenWidth*0.20,
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(Dim.D_8)

                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Image.asset(
                                    'assets/images/election_icon.png',
                                    height: screenWidth*0.18,
                                  ),
                                ),
                              ),



                              Text(
                                'View Election Results',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: screenWidth*0.04,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: Dim.D_20,),
                  Text('Upcoming Elections', style: TextStyle(color: Colors.black87, fontSize: Dim.D_30)),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Divider(color: Colors.grey, thickness: 2),
                  ),



                  SizedBox(height: Dim.D_10,),


                  if(state.status == VoterStatus.failed)
                    Center(
                      child: InkWell(
                        onTap: (){
                          refreshEvents();
                          // BlocProvider.of<VoterBloc>(context).add(FetchVoterProfileDataEvent());
                          // BlocProvider.of<VoterBloc>(context).add(FetchElectionsEvent());
                        },
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Failed to load Voter data',
                              style: TextStyle(
                                fontSize: Dim.D_20,
                                color: Colors.redAccent,
                              ),
                            ),
                            SizedBox(height: Dim.D_5,),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(CupertinoIcons.arrow_2_circlepath_circle_fill),
                                SizedBox(width: Dim.D_10,),
                                Text(
                                  'Tap here to try again',
                                  style: TextStyle(
                                    fontSize: Dim.D_20,
                                    color: Colors.grey,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (state.status == VoterStatus.electionFetching)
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



                  else if (state.status == VoterStatus.electionFetched && state.elections.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 50),
                      child: Center(child: Text('No Upcoming Elections')),
                    )

                  else if (state.status == VoterStatus.electionFetched && state.elections.isNotEmpty)
                      Expanded(
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: BouncingScrollPhysics(),
                          itemCount: state.elections.length,
                          itemBuilder: (context, index) {
                            final election = state.elections[index];
                            String formattedDate = formatDateToString(election.date);
                            bool isElectionExpired() {
                              final now = DateTime.now();
                              return election.date.isBefore(DateTime(now.year, now.month, now.day));
                            }

                            return (isElectionExpired() == true ) ? SizedBox.shrink() : InkWell(
                              onTap: () {
                                Navigator.pushNamed(context, AppRoutes.ON_VOTER_ELECTION_DETAILS_SCREEN, arguments: election)
                                    .then((value) {
                                  BlocProvider.of<VoterBloc>(context).add(FetchElectionsEvent());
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
