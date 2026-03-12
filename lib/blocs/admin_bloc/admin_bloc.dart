import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:voting_system/dataProvider/models/submitted_elections_model.dart';

import '../../dataProvider/models/election_model.dart';
import '../../dataProvider/models/voter_model.dart';
import '../../dataProvider/models/voter_profile.dart';
import '../../helper/resources/common_keys.dart';

part 'admin_event.dart';
part 'admin_state.dart';

class AdminBloc extends Bloc<AdminEvent, AdminState> {
  AdminBloc() : super(AdminState()) {

    on<AddElectionEvent>(_addElectionEvent);
    on<UpdateElectionEvent>(_updateElectionEvent);
    on<FetchUpcomingElectionsEvent>(_fetchUpcomingElectionsEvent);

    on<FetchRegisteredVotersEvent>(_fetchRegisteredVotersEvent);
    on<FetchAllSubmittedElections>(_onFetchAllSubmittedElections);

    on<DeleteElectionEvent>(_deleteElectionEvent);
    on<DeleteVoterEvent>(_deleteVoterEvent);

    on<AdminEvent>((event, emit) {
      // TODO: implement event handler
    });
  }


  FutureOr<void> _addElectionEvent(AddElectionEvent event, Emitter<AdminState> emit)async {

    emit(state.copyWith(status: AdminStatus.electionAdding));

    final election = event.election;

    print('Election Details: ${election.electionId}');
    print('Election Details: ${election.title}');
    print('Election Details: ${election.type}');
    print('Election Details: ${election.date}');
    print('Election Details: ${election.candidates[0].name}');
    print('Election Details: ${election.candidates.length}');
    print('Election Details: ${election.candidates[0].designation}');



    try {
      print('Adding Election to firebase');


      final String electionId = election.electionId;
      final CollectionReference electionCollection =
      FirebaseFirestore.instance.collection(STR_ELECTION_COLLECTION_KEY);

      final QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('elections')
          .where('title', isEqualTo: event.election.title)
          .get();

      // If the querySnapshot has any documents, it means the employeeId already exists
      if (querySnapshot.docs.isNotEmpty) {
        emit(state.copyWith(
            status: AdminStatus.failed,
            errorMessage: 'Election Title already exists. Please choose another.'));
        return;
      }

      // Upload candidate images and get their URLs
      final List<Map<String, dynamic>> candidatesData = [];
      for (var candidate in election.candidates) {
        String? imageUrl;
        if (candidate.image != null) {
          // Upload image to Firebase Storage
          final storageRef = FirebaseStorage.instance
              .ref()
              .child('candidate_images/${candidate.candidateId}');
          final uploadTask = await storageRef.putFile(candidate.image!);
          imageUrl = await uploadTask.ref.getDownloadURL();
        }

        // Add candidate data to the list
        candidatesData.add({
          'candidateId': candidate.candidateId,
          'name': candidate.name,
          'party': candidate.party,
          'designation': candidate.designation,
          'imageUrl': imageUrl,
        });
      }

      // Save election details in Firestore
      // final String electionId = election.electionId;
      // final CollectionReference electionCollection =
      // FirebaseFirestore.instance.collection(STR_ELECTION_COLLECTION_KEY);
      await electionCollection.doc(electionId).set({
        'electionId': election.electionId,
        'title': election.title,
        'type': election.type,
        'date': election.date,
        'candidates': candidatesData,
      });

      // Emit success state
      emit(state.copyWith(status: AdminStatus.electionAdded));
    } catch (e) {
      emit(state.copyWith(
          status: AdminStatus.failed, errorMessage: e.toString()));
    }


    // try {
    //
    //   print('Adding Election to firebase');
    //
    //   // User created successfully, now save admin details in Firestore
    //   final String electionId = election.electionId;
    //
    //   final CollectionReference electionCollection =
    //   FirebaseFirestore.instance.collection(STR_ELECTION_COLLECTION_KEY);
    //   await electionCollection.doc(electionId).set({
    //
    //
    //
    //   });
    //
    //   // Emit success state
    //   emit(state.copyWith(status: AdminStatus.electionAdded));
    //     } catch (e) {
    //
    //   emit(state.copyWith(
    //       status: AdminStatus.failed, errorMessage: e.toString()));
    // }



  }


  FutureOr<void> _updateElectionEvent(UpdateElectionEvent event, Emitter<AdminState> emit)async {

    emit(state.copyWith(status: AdminStatus.electionUpdating));

    final election = event.election;


    try {
      print('Adding Election to firebase');


      final String electionId = election.electionId;
      final CollectionReference electionCollection =
      FirebaseFirestore.instance.collection(STR_ELECTION_COLLECTION_KEY);


      // Upload candidate images and get their URLs
      final List<Map<String, dynamic>> candidatesData = [];
      for (var candidate in election.candidates) {
        String? imageUrl;
        if (candidate.image != null) {

          final imagePath = candidate.image?.path;

          if(imagePath!.contains('https')){
            imageUrl = imagePath;
          } else {
            // Upload image to Firebase Storage
            final storageRef = FirebaseStorage.instance
                .ref()
                .child('candidate_images/${candidate.candidateId}');
            final uploadTask = await storageRef.putFile(candidate.image!);
            imageUrl = await uploadTask.ref.getDownloadURL();
          }

        }

        // Add candidate data to the list
        candidatesData.add({
          'candidateId': candidate.candidateId,
          'name': candidate.name,
          'party': candidate.party,
          'designation': candidate.designation,
          'imageUrl': imageUrl,
        });
      }

      await electionCollection.doc(electionId).set({
        'electionId': election.electionId,
        'title': election.title,
        'type': election.type,
        'date': election.date,
        'candidates': candidatesData,
      });

      // Emit success state
      emit(state.copyWith(status: AdminStatus.electionUpdated));
    } catch (e) {
      emit(state.copyWith(
          status: AdminStatus.failed, errorMessage: e.toString()));
    }


  }

  FutureOr<void> _fetchUpcomingElectionsEvent(FetchUpcomingElectionsEvent event, Emitter<AdminState> emit)async {

    emit(state.copyWith(status: AdminStatus.electionFetching));


    print('Fetching Elections');


    try {
      final List<ElectionModel> upcomingElections = [];

      // Fetch the elections from Firebase
      final CollectionReference electionCollection =
      FirebaseFirestore.instance.collection(STR_ELECTION_COLLECTION_KEY);

      final QuerySnapshot querySnapshot = await electionCollection.get();

      for (var doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;

        final List<CandidateModel> candidates = (data['candidates'] as List)
            .map((candidateData) => CandidateModel(
          candidateId: candidateData['candidateId'],
          name: candidateData['name'],
          party: candidateData['party'],
          designation: candidateData['designation'],
          image: candidateData['imageUrl'] != null
              ? File(candidateData['imageUrl'])
              : null, // If you want to handle image files locally
        ))
            .toList();

        print('IMAGE URL: ${candidates[0].image}');

        final election = ElectionModel(
          electionId: data['electionId'],
          title: data['title'],
          type: data['type'],
          date: (data['date'] as Timestamp).toDate(),
          candidates: candidates,
        );



        upcomingElections.add(election);
      }

      print('Elections Fetched');
      print('Upcoming Elections: ${upcomingElections.length}');
      print('Upcoming Elections Candidates: ${upcomingElections[0].candidates.length}');

      emit(state.copyWith(
        elections: upcomingElections,
        status: AdminStatus.electionFetched,
      ));
    }catch (e) {
      emit(state.copyWith(
          status: AdminStatus.failed, errorMessage: e.toString()));
    }

  }

  FutureOr<void> _fetchRegisteredVotersEvent(FetchRegisteredVotersEvent event, Emitter<AdminState> emit) async {
    emit(state.copyWith(status: AdminStatus.registeredVotersFetching));

    print('Fetching Registered Voters');

    try {
      final List<VoterProfile> voterProfiles = [];
      final List<VoterModel> voters = [];

      final CollectionReference voterCollection =
      FirebaseFirestore.instance.collection('voter');

      final CollectionReference voterProfileCollection =
      FirebaseFirestore.instance.collection('voter_profile');

      final QuerySnapshot voterQuerySnapshot = await voterCollection.get();
      final QuerySnapshot voterProfileQuerySnapshot = await voterProfileCollection.get();

      // Fetch voter profiles
      for (var doc in voterProfileQuerySnapshot.docs) {
        final VoterProfile voterProfile = VoterProfile.fromJson(doc.data() as Map<String, dynamic>);
        voterProfiles.add(voterProfile);
      }

      // Extract CNICs from voter profiles
      final Set<String> voterProfileCnicSet = voterProfiles.map((profile) => profile.cnic).toSet();

      // Fetch voters and filter out those with a profile
      for (var doc in voterQuerySnapshot.docs) {
        final VoterModel voter = VoterModel.fromJson(doc.data() as Map<String, dynamic>);
        if (!voterProfileCnicSet.contains(voter.cnic)) {
          voters.add(voter);
        }
      }

      emit(state.copyWith(
        voterProfiles: voterProfiles,
        voters: voters,
        status: AdminStatus.registeredVotersFetched,
      ));
    } catch (e) {
      emit(state.copyWith(
          status: AdminStatus.failed, errorMessage: e.toString()));
    }
  }


  // FutureOr<void> _fetchRegisteredVotersEvent(FetchRegisteredVotersEvent event, Emitter<AdminState> emit)async {
  //
  //   emit(state.copyWith(status: AdminStatus.registeredVotersFetching));
  //
  //
  //   print('Fetching Registered Voters');
  //
  //
  //   try {
  //     final List<VoterProfile> voterProfiles = [];
  //     final List<VoterModel> voters = [];
  //
  //
  //     final CollectionReference voterCollection =
  //     FirebaseFirestore.instance.collection('voter');
  //
  //     final CollectionReference voterProfileCollection =
  //     FirebaseFirestore.instance.collection('voter_profile');
  //
  //     final QuerySnapshot voterQuerySnapshot = await voterCollection.get();
  //     final QuerySnapshot querySnapshot = await voterProfileCollection.get();
  //
  //
  //     for (var doc in voterQuerySnapshot.docs) {
  //
  //       final VoterModel voter = VoterModel.fromJson(doc.data() as Map<String, dynamic>);
  //
  //       final data = doc.data() as Map<String, dynamic>;
  //
  //       voters.add(voter);
  //     }
  //
  //
  //     for (var doc in querySnapshot.docs) {
  //
  //       final VoterProfile voterProfile = VoterProfile.fromJson(doc.data() as Map<String, dynamic>);
  //
  //       final data = doc.data() as Map<String, dynamic>;
  //
  //       voterProfiles.add(voterProfile);
  //     }
  //
  //     // new function to remove voter from voters if its cnic is in voterProfiles,
  //     // if the collection doenst exist or is empty, simply send empty list to the state instead of range error
  //
  //
  //
  //     if(querySnapshot.docs.isEmpty){
  //       emit(state.copyWith(
  //         voterProfiles: voterProfiles,
  //         status: AdminStatus.registeredVotersFetched,
  //       ));
  //     } else {
  //       for (var doc in querySnapshot.docs) {
  //
  //         final VoterProfile voterProfile = VoterProfile.fromJson(doc.data() as Map<String, dynamic>);
  //
  //         final data = doc.data() as Map<String, dynamic>;
  //
  //         voterProfiles.add(voterProfile);
  //       }
  //
  //       print('Voters Fetched');
  //       print('Voters: ${voterProfiles.length}');
  //       print('Voters: ${voterProfiles[0].email}');
  //
  //
  //     }
  //
  //     emit(state.copyWith(
  //       voterProfiles: voterProfiles,
  //       voters: voters,
  //       status: AdminStatus.registeredVotersFetched,
  //     ));
  //
  //
  //   }catch (e) {
  //     emit(state.copyWith(
  //         status: AdminStatus.failed, errorMessage: e.toString()));
  //   }
  //
  // }


  FutureOr<void> _deleteElectionEvent(DeleteElectionEvent event, Emitter<AdminState> emit)async {

    emit(state.copyWith(status: AdminStatus.electionDeleting));

    try {

      final electionCollection = FirebaseFirestore.instance.collection('elections');
      final electionSnapshot = await electionCollection.where('electionId', isEqualTo: event.electionId).get();
      if (electionSnapshot.docs.isNotEmpty) {
        await electionSnapshot.docs.first.reference.delete();
      }

      emit(state.copyWith(status: AdminStatus.electionDeleted));
    } catch (e) {
      emit(state.copyWith(
          status: AdminStatus.failed, errorMessage: e.toString()));
      debugPrint('Error deleting Election: $e');
    }

  }



  Future<void> _onFetchAllSubmittedElections(FetchAllSubmittedElections event, Emitter<AdminState> emit) async {
    emit(state.copyWith(status: AdminStatus.submittedElectionsFetching));

    try {
      final QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('submitted_elections')
          .get();

      List<SubmittedElectionModel> elections = querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final List<dynamic> candidatesData = data['candidates'];
        final List<CandidateModel> candidates = candidatesData.map((candidateData) {
          return CandidateModel(
            candidateId: candidateData['candidateId'],
            name: candidateData['name'],
            party: candidateData['party'],
            designation: candidateData['designation'],
            image: candidateData['imageUrl'] != null
                ? File(candidateData['imageUrl'])
                : null,
          );
        }).toList();

        return SubmittedElectionModel(
          electionId: data['electionId'],
          title: data['title'],
          type: data['type'],
          date: (data['date'] as Timestamp).toDate(),
          candidates: candidates,
          voteCounts: Map<String, int>.from(data['voteCounts']),
          voters: List<String>.from(data['voters']),
        );
      }).toList();

      emit(state.copyWith(
        status: AdminStatus.submittedElectionsFetched,
        submittedElections: elections,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: AdminStatus.failed,
        errorMessage: error.toString(),
      ));
    }
  }

  FutureOr<void> _deleteVoterEvent(DeleteVoterEvent event, Emitter<AdminState> emit)async {

    emit(state.copyWith(status: AdminStatus.voterDeleting));

    try {

      final voterCollection = FirebaseFirestore.instance.collection('voter');
      final voterSnapshot = await voterCollection.where('cnic', isEqualTo: event.voterCnic).get();
      if (voterSnapshot.docs.isNotEmpty) {
        await voterSnapshot.docs.first.reference.delete();
      }

      final voterProfileCollection = FirebaseFirestore.instance.collection('voter_profile');
      final voterProfileSnapshot = await voterProfileCollection.where('cnic', isEqualTo: event.voterCnic).get();
      if (voterProfileSnapshot.docs.isNotEmpty) {
        await voterProfileSnapshot.docs.first.reference.delete();
      }

      emit(state.copyWith(status: AdminStatus.voterDeleted));

      add(FetchRegisteredVotersEvent());

    } catch (e) {
      emit(state.copyWith(
          status: AdminStatus.failed, errorMessage: e.toString()));
      debugPrint('Error deleting Voter: $e');
    }

  }


}
