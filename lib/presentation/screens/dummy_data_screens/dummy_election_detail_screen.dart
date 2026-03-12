import 'package:flutter/material.dart';
import 'package:voting_system/helper/resources/dimension_resources.dart';
import 'package:voting_system/presentation/screens/dummy_data_screens/dummy_candidate_profile.dart';
import 'package:voting_system/presentation/screens/dummy_data_screens/dummy_vote_cast_screen.dart';

class DummyElectionDetailScreen extends StatefulWidget {
  const DummyElectionDetailScreen({super.key});

  @override
  State<DummyElectionDetailScreen> createState() => _DummyElectionDetailScreenState();
}

class _DummyElectionDetailScreenState extends State<DummyElectionDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Election Details'
        ),
        // actions: [
        //   InkWell(
        //     onTap: (){
        //       Navigator.push(context, MaterialPageRoute(builder: (context)=>DummyVoteCastScreen()));
        //     },
        //     child: const Padding(
        //       padding: EdgeInsets.only(right: Dim.D_20),
        //       child: Icon(Icons.indeterminate_check_box),
        //     ),
        //   )
        // ],

      ),
      body: Padding(
        padding: const EdgeInsets.all(Dim.D_20),
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: Dim.D_20,),
              Text('STUDENT UNION ELECTIONS',style: TextStyle(
                fontSize: Dim.D_40,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple.shade600
              ),),
              const Text('Date: 2024 - 05 - 13',style: TextStyle(
                  fontSize: Dim.D_20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black38
              ),),

              SizedBox(height: Dim.D_20,),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Candidates',style: TextStyle(
                    fontSize: Dim.D_20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black38
                ),),
              ),

              ListView.builder(
                  shrinkWrap: true,
                  physics: ScrollPhysics(),
                  itemCount: 4,
                  itemBuilder: (context, index){
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: InkWell(
                        onTap: (){
                          Navigator.push(context, MaterialPageRoute(builder: (context)=>DummyCandidateProfile()));
                        },
                        child: Container(
                          height: Dim.D_90,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Dim.D_12),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.deepPurple.withOpacity(0.8),
                                Colors.blueAccent,
                              ],
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: Dim.D_10),
                            child: Center(
                              child: ListTile(
                                leading: Container(
                                  height: Dim.D_60,
                                  width: Dim.D_60,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                      image: AssetImage('assets/images/man.jpg'),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                title: const Text('Ahmad Ali', style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: Dim.D_20,
                                ),),
                                subtitle: const Text('BS Computer Science', style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w400,
                                  fontSize: Dim.D_15,
                                ),),
                                trailing: Icon(Icons.chevron_right_rounded, color: Colors.white,size: Dim.D_30,),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),




            ],
          ),
        ),
      ),
    );
  }
}
