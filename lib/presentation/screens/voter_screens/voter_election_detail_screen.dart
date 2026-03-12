import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';
import 'package:uuid/uuid.dart';
import 'package:voting_system/presentation/widgets/custom_progress_hud.dart';

import '../../../blocs/admin_bloc/admin_bloc.dart';
import '../../../blocs/voter_bloc/voter_bloc.dart';
import '../../../dataProvider/models/election_model.dart';
import '../../../helper/extensions/integer_extensions.dart';
import '../../../helper/resources/dimension_resources.dart';
import '../../../helper/utils/image_picker_utils.dart';
import '../../../helper/utils/snack_bar_utils.dart';

class VoterElectionDetailsScreen extends StatefulWidget {
  final ElectionModel election;

  const VoterElectionDetailsScreen({super.key, required this.election});

  @override
  State<VoterElectionDetailsScreen> createState() => _VoterElectionDetailsScreenState();
}

class _VoterElectionDetailsScreenState extends State<VoterElectionDetailsScreen> {
  late final ElectionModel election;
  List<CandidateModel> _candidates = [];
  final ImagePickerUtils imagePickerUtils = ImagePickerUtils();

  bool isCandidateSelectionEnabled = true;
  CandidateModel? selectedCandidate;
  final LocalAuthentication auth = LocalAuthentication();

  checkAuth() async {
    bool isAvailable = await auth.canCheckBiometrics;
    print('Is Available: $isAvailable');

    if (isAvailable) {
      bool result = await auth.authenticate(
          localizedReason: 'Scan your fingerprint to proceed',
          options: const AuthenticationOptions(
            biometricOnly: true,
          ));
      if (result) {
        BlocProvider.of<VoterBloc>(context).add(CastVoteEvent(
            election: election, selectedCandidate: selectedCandidate!));
      } else {
        print('Permission denied');

        CustomSnackBar.show(
          context,
          message: 'Permission Denied',
          backgroundColor: Colors.redAccent,
        );
      }
    } else {
      print('No Biometric sensor detected');
    }
  }

  @override
  void initState() {
    super.initState();
    election = widget.election;
    _candidates = election.candidates;

    BlocProvider.of<VoterBloc>(context).add(CheckVoterVoteCastStatusEvent(election: election));
    
  }

  bool isElectionInFuture() {
    final now = DateTime.now();
    return election.date.isAfter(DateTime(now.year, now.month, now.day));
  }

  bool isElectionExpired() {
    final now = DateTime.now();
    return election.date.isBefore(DateTime(now.year, now.month, now.day));
  }

  void toggleSelection() {
    setState(() {
      isCandidateSelectionEnabled = !isCandidateSelectionEnabled;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return BlocConsumer<VoterBloc, VoterState>(
      listener: (context, state) {


        if(state.status == VoterStatus.voteAdded){
          CustomSnackBar.show(
            context,
            message: 'Vote Successfully Added',
            backgroundColor: Colors.green,
          );
          Navigator.pop(context);
        }
        if(state.status == VoterStatus.failure){
          CustomSnackBar.show(
            context,
            message: state.errorMessage,
            backgroundColor: Colors.redAccent,
          );
        }

      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Election Details'),
            actions: [

            ],
          ),
          body: CustomProgressHUD(
            inAsyncCall: state.status == VoterStatus.voteAdding || state.status == VoterStatus.voteCastStatusChecking,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // Text('status: ${state.voteExistsStatus}'),

                      Text(
                        election.title,
                        style: const TextStyle(color: Colors.black87, fontSize: Dim.D_30),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            election.type,
                            style: const TextStyle(color: Colors.grey, fontSize: Dim.D_20),
                          ),
                          Text(
                            formatDateToString(election.date),
                            style: const TextStyle(color: Colors.grey, fontSize: Dim.D_20),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: Divider(color: Colors.grey, thickness: 1),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Candidates:',
                            style: TextStyle(color: Colors.grey, fontSize: Dim.D_20),
                          ),
                        ],
                      ),
                      const SizedBox(height: Dim.D_20),
                      Text('Selected Candidate: ${selectedCandidate?.name ?? ''} ${selectedCandidate?.candidateId ?? ''}'),
                      Container(
                        height: screenWidth * 0.9,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Dim.D_8),
                          border: Border.all(color: Colors.deepPurpleAccent),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: GridView.builder(
                            itemCount: election.candidates.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 4.0,
                                mainAxisSpacing: 4.0,
                              childAspectRatio: 1,),
                            itemBuilder: (BuildContext context, int index) {
                              final candidate = election.candidates[index];
                              final imagePath = candidate.image?.path;
                              return Stack(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        selectedCandidate = candidate;
                                      });
                                    },
                                    child: Container(
                                      width:double.infinity,
                                      // height:screenWidth*0.5,
                                      decoration:BoxDecoration(
                                        color: Colors.deepPurple.shade300,
                                        borderRadius: BorderRadius.circular(Dim.D_8),

                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(5),
                                        child: Column(
                                          children: [
                                            candidate.image != null
                                                ? ClipOval(
                                              child: CachedNetworkImage(
                                                imageUrl: imagePath ?? '',
                                                imageBuilder: (context, imageProvider) => Container(
                                                  width: screenWidth*0.15,
                                                  height: screenWidth*0.15,
                                                  decoration: BoxDecoration(
                                                    image: DecorationImage(
                                                      image: imageProvider,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                ),
                                                placeholder: (context, url) => const CircularProgressIndicator(),
                                                errorWidget: (context, url, error) => const Icon(Icons.error),
                                              ),
                                            )
                                                : Container(
                                              width: screenWidth*0.15,
                                              height: screenWidth*0.15,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(color: Colors.white),
                                              ),
                                              child:  ClipOval(
                                                child: Center(
                                                  child: Icon(Icons.person, size: screenWidth*0.15, color: Colors.white),
                                                ),
                                              ),
                                            ),
                                            Text(
                                              candidate.name,
                                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: screenWidth*0.06),
                                            ),
                                            Text(
                                              candidate.party,
                                              style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: screenWidth*0.05),
                                            ),
                                            Text(
                                              candidate.designation,
                                              style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: screenWidth*0.04),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (selectedCandidate == candidate)
                                    Positioned.fill(
                                      child: Container(
                                        color: Colors.white.withOpacity(0.4),
                                      ),
                                    ),
                                  if (isCandidateSelectionEnabled && selectedCandidate != candidate)
                                    Positioned(
                                      top: 10,
                                      right: 10,
                                      child: InkWell(
                                        onTap: () {
                                          setState(() {
                                            selectedCandidate = candidate;
                                          });
                                        },
                                        child: Container(
                                          height: Dim.D_30,
                                          width: Dim.D_30,
                                          decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 2,
                                              )),
                                        ),
                                      ),
                                    ),
                                  if (selectedCandidate == candidate)
                                    Positioned(
                                      top: 10,
                                      right: 10,
                                      child: InkWell(
                                        onTap: () {
                                          setState(() {
                                            selectedCandidate = candidate;
                                          });
                                        },
                                        child: Container(
                                          height: Dim.D_30,
                                          width: Dim.D_30,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                          ),
                                          child: const Icon(Icons.check_circle, color: Colors.deepPurpleAccent),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          if (selectedCandidate == null) {
                            CustomSnackBar.show(
                              context,
                              message: 'Please Select a candidate first',
                              backgroundColor: Colors.redAccent,
                            );
                            return;
                          } else {
                            checkAuth();
                          }
                        },
                        child: Container(
                          height: Dim.D_50,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Dim.D_12),
                            color: (selectedCandidate == null) ? Colors.grey : Colors.deepPurple.shade600,
                          ),
                          child: state.status == VoterStatus.voteAdding
                              ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                              : const Center(
                            child: Text(
                              'Cast Vote',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: Dim.D_18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                if (isElectionInFuture() && state.voteExistsStatus==false)
                  Positioned.fill(
                    child: Container(
                      color: Colors.grey.withOpacity(0.5),
                      child: Center(
                        child: Container(
                          height: screenWidth * 0.7,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Dim.D_12),
                            border: Border.all(color: Colors.deepPurpleAccent, width: Dim.D_3),
                            color: Colors.white.withOpacity(0.7),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.timelapse, size: Dim.D_150, color: Colors.deepPurpleAccent.shade200),
                                const SizedBox(height: Dim.D_10),
                                const Text(
                                  'Election Is not Live Yet',
                                  style: TextStyle(color: Colors.black87, fontSize: Dim.D_30),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (isElectionExpired() && state.voteExistsStatus==false)
                  Positioned.fill(
                    child: Container(
                      color: Colors.grey.withOpacity(0.5),
                      child: Center(
                        child: Container(
                          height: screenWidth * 0.7,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Dim.D_12),
                            border: Border.all(color: Colors.deepPurpleAccent, width: Dim.D_3),
                            color: Colors.white.withOpacity(0.7),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.timelapse, size: Dim.D_150, color: Colors.deepPurpleAccent.shade200),
                                const SizedBox(height: Dim.D_10),
                                const Text(
                                  'Election Expired',
                                  style: TextStyle(color: Colors.black87, fontSize: Dim.D_30),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                if (state.voteExistsStatus==true)
                  Positioned.fill(
                    child: Container(
                      color: Colors.grey.withOpacity(0.5),
                      child: Center(
                        child: Container(
                          height: screenWidth * 0.7,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Dim.D_12),
                            border: Border.all(color: Colors.deepPurpleAccent, width: Dim.D_3),
                            color: Colors.white.withOpacity(0.7),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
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
                                // Icon(Icons.timelapse, size: Dim.D_150, color: Colors.deepPurpleAccent.shade200),
                                const SizedBox(height: Dim.D_10),
                                const Text(
                                  'Already Voted',
                                  style: TextStyle(color: Colors.black87, fontSize: Dim.D_30),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
