import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voting_system/blocs/auth_bloc/auth_bloc.dart';
import 'package:voting_system/helper/resources/dimension_resources.dart';

import '../../../blocs/voter_bloc/voter_bloc.dart';
import '../../../helper/utils/snack_bar_utils.dart';
import '../../routes/routes.dart';

class VoterProfileSetupScreen extends StatefulWidget {
  const VoterProfileSetupScreen({super.key});

  @override
  State<VoterProfileSetupScreen> createState() => _VoterProfileSetupScreenState();
}

class _VoterProfileSetupScreenState extends State<VoterProfileSetupScreen> {

  @override
  void initState(){
    super.initState();
    BlocProvider.of<VoterBloc>(context).add(FetchVoterProfileStatusEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<VoterBloc, VoterState>(
      listener: (context, state) {
        if(state.profileStatus == VoterProfileStatus.voterProfileExists){
          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.ON_VOTER_HOME_SCREEN, (route) => false);
        }

        if(state.status == VoterStatus.voterProfileAdded){
          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.ON_VOTER_HOME_SCREEN, (route) => false);
        }

        if(state.status == VoterStatus.loggedOut){
          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.ON_LOGIN_SCREEN, (route) => false);
        }

      },
      builder: (context, state) {

        final voterData = state.voterData;

        return Scaffold(
          appBar: AppBar(
            title: Text('Profile Setup'),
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
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              
              
                  if(state.status == VoterStatus.voterProfileFetching)
                    Padding(
                      padding: const EdgeInsets.only(top: Dim.D_200),
                      child: Center(child: CircularProgressIndicator()),
                    ),
              
                  if(state.status == VoterStatus.voterDataLoaded && state.voterData != null && state.profileStatus == VoterProfileStatus.voterProfileDoesNotExist)
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome ${voterData?.name ?? ''}', style: TextStyle(
                          color: Colors.black54,
                          fontSize: Dim.D_30,
                          fontWeight: FontWeight.w700,
                        ),),
                        Text('Please add your Biometrics.', style: TextStyle(
                          color: Colors.black54,
                          fontSize: Dim.D_20,
                          fontWeight: FontWeight.w400,
                        ),),
                        SizedBox(height: Dim.D_30,),
                        Text('Email:', style: TextStyle(
                          color: Colors.black87,
                          fontSize: Dim.D_20,
                          fontWeight: FontWeight.bold,
                        ),),
                        Text('${voterData?.email ?? ''}', style: TextStyle(
                          color: Colors.black54,
                          fontSize: Dim.D_20,
                          fontWeight: FontWeight.w400,
                        ),),
                        SizedBox(height: Dim.D_15,),
                        Text('CNIC:', style: TextStyle(
                          color: Colors.black87,
                          fontSize: Dim.D_20,
                          fontWeight: FontWeight.bold,
                        ),),
                        Text('${voterData?.cnic ?? ''}', style: TextStyle(
                          color: Colors.black54,
                          fontSize: Dim.D_20,
                          fontWeight: FontWeight.w400,
                        ),),
              
                        SizedBox(height: Dim.D_20,),
              
                        if(state.voterImage == null)
                          Stack(
                            children: [
                              InkWell(
                                onTap: (){
                                  context.read<VoterBloc>().add(SelectVoterImageEvent());
                                },
                                child: Center(
                                  child: Column(
                                    children: [
                                      Container(
                                        height: Dim.D_150,
                                        width: Dim.D_150,
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.grey
                                        ),
                                        child: Center(
                                          child: Icon(Icons.person, size: 120, color: Colors.black38,),
                                        ),
                                      ),
                                      SizedBox(height: Dim.D_10,),
                                      Text('Select Image', style: TextStyle(
                                          fontSize: Dim.D_20,
                                          decoration: TextDecoration.underline
                                      ),)
                                    ],
                                  ),
                                ),
                              ),
                              if(state.readingImage == true)
                                Positioned.fill(
                                  child: Container(
                                    color: Colors.white.withOpacity(0.5),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.deepPurple,
                                      ),
                                    ),
                                  ),
              
                                )
                            ],
                          ),
              
                        if(state.voterImage != null)
                          Stack(
                            children: [
                              InkWell(
                                onTap: (){
                                  context.read<VoterBloc>().add(SelectVoterImageEvent());
                                },
                                child: Center(
                                  child: Column(
                                    children: [
                                      Container(
                                        height: Dim.D_150,
                                        width: Dim.D_150,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.grey,
                                          image: DecorationImage(
                                            image: FileImage(File(state.voterImage!.path.toString())), // Assuming state.voterImage is a File
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: Dim.D_10,),
                                      Text('Select another image', style: TextStyle(
                                          fontSize: Dim.D_20,
                                          decoration: TextDecoration.underline
                                      ),)
                                    ],
                                  ),
                                ),
                              ),
                              if(state.readingImage == true)
                                Positioned.fill(
                                  child: Container(
                                    color: Colors.white.withOpacity(0.5),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.deepPurple,
                                      ),
                                    ),
                                  ),
              
                                )
                            ],
                          ),
              
                        SizedBox(height: Dim.D_40,),
              
                        if(state.profileImageStatus == ProfileImageStatus.unverified)
                          Center(
                            child: Column(
                              children: [
                                Text(
                                  'Face not detected in the image',
                                  style: TextStyle(
                                    fontSize: Dim.D_15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.redAccent
                                  ),
                                ),
                                Text(
                                  'Please take another photo',
                                  style: TextStyle(
                                      fontSize: Dim.D_15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.redAccent
                                  ),
                                ),
                              ],
                            ),
                          ),
              
                        if(state.profileImageStatus == ProfileImageStatus.verified)
                          Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified, color: Colors.green, size: Dim.D_15,),
                                SizedBox(width: Dim.D_10,),
                                Text(
                                  'Profile Image Verified',
                                  style: TextStyle(
                                      fontSize: Dim.D_15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green
                                  ),
                                ),
                              ],
                            ),
                          ),
              
              
              
                        SizedBox(height: Dim.D_100,),
              
                        InkWell(
                          onTap: (){
              
                            if (state.status == VoterStatus.voterProfileAdding) {
              
                              CustomSnackBar.show(
                                context,
                                message: 'Processing... Please Wait',
                                backgroundColor: Colors.redAccent,
                              );
              
                              return;
                            }
              
                            else if (state.profileImageStatus == ProfileImageStatus.verified
                                && state.profileImageUrl.length >5
                                && state.status == VoterStatus.voterDataLoaded
                                && state.voterData != null && state.readingImage == false && state.status != VoterStatus.voterProfileAdding){
                              _addVoterProfile(state);
                            }
                          },
                          child: Container(
                            height: Dim.D_50,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: (state.profileImageStatus == ProfileImageStatus.verified && state.profileImageUrl.length >5 && state.status == VoterStatus.voterDataLoaded && state.voterData != null) ?
                              LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.deepPurple.shade600,
                                  Colors.blueAccent,
                                ],
                              ) : LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.grey,
                                  Colors.grey,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(Dim.D_12),
                            ),
                            child: Center(
                              child: (state.status == VoterStatus.voterProfileAdding)
                                  ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                                  : const Text(
                                'Submit',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: Dim.D_20,
                                    fontWeight: FontWeight.w500
                                ),
                              ),
                            ),
                          ),
                        )
              
                      ],
                    )
              
              
              
              
                ],
              ),
            ),
          ),

        );
      },
    );
  }


  void _addVoterProfile(VoterState state) {
    if (state.profileImageStatus == ProfileImageStatus.verified && state.profileImageUrl.length >5 && state.status == VoterStatus.voterDataLoaded && state.voterData != null) {
      final voterData = state.voterData;
      BlocProvider.of<VoterBloc>(context).add(AddVoterProfileEvent(
        name: voterData!.name,
        email: voterData!.email,
        cnic: voterData!.cnic,
        profileImageUrl: state.profileImageUrl,
      ));

    }
  }

}
