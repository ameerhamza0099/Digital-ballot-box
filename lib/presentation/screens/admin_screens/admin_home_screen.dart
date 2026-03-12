import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voting_system/blocs/auth_bloc/auth_bloc.dart';
import 'package:voting_system/helper/resources/dimension_resources.dart';
import 'package:voting_system/presentation/routes/routes.dart';
import 'package:voting_system/presentation/screens/admin_screens/admin_user_management_screen.dart';
import 'package:voting_system/presentation/screens/admin_screens/elections_screen.dart';

import '../../../blocs/admin_bloc/admin_bloc.dart';
import 'add_election_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({Key? key}) : super(key: key);

  @override
  _AdminHomeScreenState createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  @override
  Widget build(BuildContext context) {

    final screenWidth = MediaQuery.of(context).size.width;

    return BlocConsumer<AdminBloc, AdminState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text('Admin Dashboard'),
            actions: [
              InkWell(
                onTap: (){

                  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.ON_LOGIN_SCREEN, (route) => false);
                },
                child: Icon(
                  Icons.logout_rounded, color: Colors.white,
                ),
              )
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [

                SizedBox(height: Dim.D_40,),

                InkWell(
                  onTap: (){

                    Navigator.pushNamed(context, AppRoutes.ON_SUBMITTED_ELECTIONS_SCREEN);

                    // Navigator.push(context, MaterialPageRoute(builder: (context)=>ElectionsScreen()));

                  },
                  child: Container(
                    height: screenWidth*0.4,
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
                              height: screenWidth*0.25,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(Dim.D_8)

                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Image.asset(
                                  'assets/images/election_icon.png',
                                  height: screenWidth*0.2,
                                ),
                              ),
                            ),
                            // Icon(CupertinoIcons.archivebox_fill, size: screenWidth*0.2, color: Colors.white,),
                            SizedBox(height: Dim.D_10,),
                            Text(
                              'Submitted Elections',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: screenWidth*0.05,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: Dim.D_20,),

               Row(
                 mainAxisAlignment: MainAxisAlignment.spaceAround,
                 crossAxisAlignment: CrossAxisAlignment.center,
                 children: [
                   InkWell(
                     onTap: (){

                       Navigator.pushNamed(context, AppRoutes.ON_UPCOMING_ELECTION_SCREEN);

                       // Navigator.push(context, MaterialPageRoute(builder: (context)=>ElectionsScreen()));

                     },
                     child: Container(
                       height: screenWidth*0.4,
                       width: screenWidth*0.4,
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
                               Icon(CupertinoIcons.archivebox_fill, size: screenWidth*0.2, color: Colors.white,),
                               SizedBox(height: Dim.D_15,),
                               Text(
                                 'Manage Elections',
                                 style: TextStyle(
                                   color: Colors.white,
                                   fontSize: screenWidth*0.05,
                                 ),
                               ),
                             ],
                           ),
                         ),
                       ),
                     ),
                   ),

                   InkWell(
                     onTap: (){
                       Navigator.pushNamed(context, AppRoutes.ON_ADD_ELECTION_SCREEN);
                     },
                     child: Container(
                       height: screenWidth*0.4,
                       width: screenWidth*0.4,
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
                               Icon(CupertinoIcons.archivebox, size: screenWidth*0.2, color: Colors.white,),
                               SizedBox(height: Dim.D_15,),
                               Text(
                                 'Create Election',
                                 style: TextStyle(
                                   color: Colors.white,
                                   fontSize: screenWidth*0.05,
                                 ),
                               ),
                             ],
                           ),
                         ),
                       ),
                     ),
                   )
                 ],
               ),
                SizedBox(height: Dim.D_20,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: (){

                        Navigator.pushNamed(context, AppRoutes.ON_REGISTERED_VOTERS_SCREEN);

                        // Navigator.push(context, MaterialPageRoute(builder: (context)=>AdminUserManagementScreen()));
                      },
                      child: Container(
                        height: screenWidth*0.4,
                        width: screenWidth*0.4,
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
                                Icon(CupertinoIcons.person_2_alt, size: screenWidth*0.2, color: Colors.white,),
                                SizedBox(height: Dim.D_15,),
                                Text(
                                  'Registered Voters',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: screenWidth*0.05,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    InkWell(
                      onTap: (){
                        Navigator.pushNamed(context, AppRoutes.ON_ADD_VOTER_PROFILE_SCREEN);
                      },
                      child: Container(
                        height: screenWidth*0.4,
                        width: screenWidth*0.4,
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
                                Icon(CupertinoIcons.person_alt, size: screenWidth*0.2, color: Colors.white,),
                                SizedBox(height: Dim.D_15,),
                                Text(
                                  'Add Voter',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: screenWidth*0.05,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  ],
                ),

              ],
            ),
          ),
          // floatingActionButton: Column(
          //   mainAxisAlignment: MainAxisAlignment.end,
          //   crossAxisAlignment: CrossAxisAlignment.end,
          //   children: [
          //     FloatingActionButton(
          //       backgroundColor: Colors.deepPurple.shade600,
          //       child: Icon(Icons.how_to_vote, color: Colors.white,),
          //       onPressed: () {
          //         Navigator.push(context, MaterialPageRoute(builder: (context)=>ElectionsScreen()));
          //
          //       },
          //     ),
          //     SizedBox(height: 10),
          //     FloatingActionButton(
          //       backgroundColor: Colors.deepPurple.shade600,
          //       child: Icon(Icons.person, color: Colors.white,),
          //       onPressed: () {
          //         Navigator.push(context, MaterialPageRoute(builder: (context)=>AdminUserManagementScreen()));
          //       },
          //     ),
          //   ],
          // ),
        );
      },
    );
  }
}
