import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:equatable/equatable.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voting_system/dataProvider/models/voter_model.dart';
import 'package:voting_system/dataProvider/models/voter_profile.dart';
import 'package:voting_system/helper/utils/hive_utils.dart';
import 'package:image/image.dart' as img;
import 'package:http/http.dart' as http;


import '../../dataProvider/models/election_model.dart';
import '../../helper/resources/common_keys.dart';
import '../../helper/utils/image_picker_utils.dart';

part 'voter_event.dart';
part 'voter_state.dart';

class VoterBloc extends Bloc<VoterEvent, VoterState> {

  final ImagePickerUtils imagePickerUtils;

  VoterBloc(this.imagePickerUtils) : super(VoterState()) {
    on<SelectVoterImageEvent>(_selectVoterImage);
   on<FetchVoterProfileStatusEvent>(_fetchVoterProfileStatus);
   on<AddVoterProfileEvent>(_addVoterProfileEvent);
   on<FetchVoterProfileDataEvent>(_fetchVoterProfileData);
    on<FetchElectionsEvent>(_fetchUpcomingElectionsEvent);
    on<CheckVoterVoteCastStatusEvent>(_checkVoterVoteCastStatusEvent);
    on<CastVoteEvent>(_castVoteEvent);
   on<LogoutVoterEvent>(logoutEvent);
  }

  FutureOr<void> _fetchUpcomingElectionsEvent(FetchElectionsEvent event, Emitter<VoterState> emit)async {

    emit(state.copyWith(status: VoterStatus.electionFetching));


    print('Fetching Elections');


    try {
      final List<ElectionModel> upcomingElections = [];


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


        final election = ElectionModel(
          electionId: data['electionId'],
          title: data['title'],
          type: data['type'],
          date: (data['date'] as Timestamp).toDate(),
          candidates: candidates,
        );



        upcomingElections.add(election);
      }

      emit(state.copyWith(
        elections: upcomingElections,
        status: VoterStatus.electionFetched,
      ));
    }catch (e) {
      emit(state.copyWith(
          status: VoterStatus.failed, errorMessage: e.toString()));
    }

  }



  Future<void> _selectVoterImage(
      SelectVoterImageEvent event,
      Emitter<VoterState> emit,
      ) async {


    emit(state.copyWith(readingImage: true));

    XFile? file = await imagePickerUtils.cameraCapture();
    File? _personImage = File(file!.path);

    bool isImageVerified = await imageFaceDetection(_personImage);

    if (isImageVerified) {
      // Upload the image to Firebase Storage
      try {
        String fileName = 'voter_image_${DateTime.now().millisecondsSinceEpoch}';
        firebase_storage.Reference ref = firebase_storage.FirebaseStorage.instance
            .ref()
            .child('voter_images')
            .child(fileName);
        await ref.putFile(_personImage);

        // Get the download URL
        String downloadURL = await ref.getDownloadURL();

        // Emit the updated state with the voter image URL and profileImageStatus
        emit(state.copyWith(
          readingImage: false,
          voterImage: file,
          profileImageUrl: downloadURL,
          profileImageStatus: ProfileImageStatus.verified,
        ));
      } catch (error) {
        print('Error uploading image to Firebase Storage: $error');

        emit(state.copyWith(
          readingImage: false,
          profileImageStatus: ProfileImageStatus.unverified,
          errorMessage: 'Error uploading image',
        ));
      }
    } else {
      // If image verification fails, emit state with unverified status
      emit(state.copyWith(
        readingImage: false,
        voterImage: file,
        profileImageStatus: ProfileImageStatus.unverified,
        errorMessage: 'Face not detected in the image',
      ));
    }
  }


  Future<bool> imageFaceDetection(File source) async {
    final faceDetector = GoogleMlKit.vision.faceDetector(FaceDetectorOptions(
      enableClassification: true,
      enableContours: true,
      enableLandmarks: true,
      enableTracking: true,
      minFaceSize: 0.1,
      performanceMode: FaceDetectorMode.fast,
    ));

    final InputImage inputImage = InputImage.fromFile(source);

    final List<Face> faces = await faceDetector.processImage(inputImage);

    for (Face face in faces) {
      final FaceLandmark? leftEye = face.landmarks[FaceLandmarkType.leftEye];
      final FaceLandmark? rightEye = face.landmarks[FaceLandmarkType.rightEye];
      final FaceLandmark? noseBase = face.landmarks[FaceLandmarkType.noseBase];
      final FaceLandmark? bottomMouth = face.landmarks[FaceLandmarkType.bottomMouth];

      if (leftEye != null && rightEye != null && noseBase != null && bottomMouth != null) {
        // If all required landmarks are detected, consider the image as verified
        faceDetector.close();
        return true;
      }
    }

    faceDetector.close();
    return false;
  }




  FutureOr<void> _fetchVoterProfileStatus(
      FetchVoterProfileStatusEvent event,
      Emitter<VoterState> emit,
      ) async {
    emit(state.copyWith(status: VoterStatus.voterProfileFetching));

    print('Checking Status\nChecking Status\nChecking Status\nChecking Status\nChecking Status\n');


    final voterId = await _getUserIDFromPreferences();

      final DocumentSnapshot voterDoc = await FirebaseFirestore.instance
          .collection('voter_profile')
          .doc(voterId)
          .get();

      print('CHECKING VOTER STATUS\nCHECKING VOTER STATUS\nCHECKING VOTER STATUS\nCHECKING VOTER STATUS\n');
      print(voterDoc);

      if (voterDoc.exists) {
        emit(state.copyWith(profileStatus: VoterProfileStatus.voterProfileExists));
      } else {
        final DocumentSnapshot voterDataDoc = await FirebaseFirestore.instance
            .collection('voter')
            .doc(voterId)
            .get();

        if (voterDataDoc.exists) {
          final VoterModel voterData = VoterModel.fromJson(voterDataDoc.data() as Map<String, dynamic>);
          emit(state.copyWith(
            voterData: voterData,
            status: VoterStatus.voterDataLoaded,
            profileStatus: VoterProfileStatus.voterProfileDoesNotExist,
          ));
        } else {
          emit(state.copyWith(
            status: VoterStatus.failed,
            profileStatus: VoterProfileStatus.voterProfileDoesNotExist, // Move this here
            errorMessage: 'Voter data not found',
          ));
        }
      }





  }


  FutureOr<void> _addVoterProfileEvent(
      AddVoterProfileEvent event,
      Emitter<VoterState> emit,
      ) async {
    emit(state.copyWith(status: VoterStatus.voterProfileAdding));
    final userId = await _getUserIDFromPreferences();
    try {

      final CollectionReference voterProfileCollection =
      FirebaseFirestore.instance.collection('voter_profile');
      await voterProfileCollection.doc(userId).set({
        STR_EMAIL: event.email,
        STR_NAME: event.name,
        STR_ROLE: STR_VOTER_ROLE,
        'cnic': event.cnic,
        'profileImageUrl': event.profileImageUrl,
      });

      emit(state.copyWith(status: VoterStatus.voterProfileAdded));

    } catch (e){
      emit(state.copyWith(
          status: VoterStatus.failed, errorMessage: e.toString()));

    }



  }


  FutureOr<void> _checkVoterVoteCastStatusEvent(
      CheckVoterVoteCastStatusEvent event,
      Emitter<VoterState> emit,
      ) async {
    emit(state.copyWith(status: VoterStatus.voteCastStatusChecking));

    final electionId = event.election.electionId;
    final cnic = HiveBox().getValue(key: 'cnic');

    try {
      final CollectionReference submittedElectionsCollection =
      FirebaseFirestore.instance.collection('submitted_elections');

      // Get the document for the specific election
      final DocumentSnapshot docSnapshot = await submittedElectionsCollection.doc(electionId).get();

      if (docSnapshot.exists) {
        // Document exists, check the voters list
        final List<String> votersList = List<String>.from(docSnapshot.get('voters'));

        if (votersList.contains(cnic.toString())) {
          // CNIC found in voters list
          emit(state.copyWith(status: VoterStatus.voteCastFound, voteExistsStatus: true));
        } else {
          // CNIC not found in voters list
          emit(state.copyWith(status: VoterStatus.voteCastNotFound, voteExistsStatus:  false));
        }
      } else {
        // Document does not exist
        emit(state.copyWith(status: VoterStatus.voteCastNotFound, voteExistsStatus: false));
      }
    } catch (e) {
      emit(state.copyWith(status: VoterStatus.failed, errorMessage: e.toString()));
    }
  }


  // FutureOr<void> _checkVoterVoteCastStatusEvent(
  //     CheckVoterVoteCastStatusEvent event,
  //     Emitter<VoterState> emit,
  //     ) async {
  //   emit(state.copyWith(status: VoterStatus.voteCastStatusChecking));
  //
  //
  //   final electionId = event.election.electionId;
  //
  //   final cnic = HiveBox().getValue(key: 'cnic');
  //
  //   try {
  //
  //
  //     final CollectionReference submittedElectionsCollection =
  //     FirebaseFirestore.instance.collection('submitted_elections');
  //
  //
  //     //in this submitted_elections, you know the structure, the voters list is saving cnic of voter, match those cnic with the hive values and emit status accordingly
  //
  //     //structure of doc, you have to check the votersList
  //
  //     // if (docSnapshot.exists) {
  //     //   // Document already exists, update the voters list and vote counts
  //     //   votersList = List<String>.from(docSnapshot.get('voters'));
  //     //   voteCounts = Map<String, int>.from(docSnapshot.get('voteCounts'));
  //     // } else {
  //     //   // Document does not exist, initialize the voters list and vote counts
  //     //   votersList.add(cnic.toString());
  //     //   for (var candidate in election.candidates) {
  //     //     voteCounts[candidate.candidateId] = 0;
  //     //   }
  //     // }
  //     //
  //     // // Increment the vote count for the selected candidate
  //     // voteCounts[selectedCandidate.candidateId] = (voteCounts[selectedCandidate.candidateId] ?? 0) + 1;
  //     //
  //     // // Update the voters list
  //     // if (!votersList.contains(cnic.toString())) {
  //     //   votersList.add(cnic.toString());
  //     // }
  //     //
  //     // // Update the document
  //     // await submittedElectionsCollection.doc(electionId).set({
  //     //   'electionId': election.electionId,
  //     //   'title': election.title,
  //     //   'type': election.type,
  //     //   'date': election.date,
  //     //   'candidates': candidatesData,
  //     //   'voters': votersList,
  //     //   'voteCounts': voteCounts,
  //     // }, SetOptions(merge: true));
  //
  //
  //     // if found
  //     emit(state.copyWith(status: VoterStatus.voteCastFound));
  //
  //     //else if not found
  //     emit(state.copyWith(status: VoterStatus.voteCastNotFound));
  //
  //
  //   } catch (e){
  //     emit(state.copyWith(
  //         status: VoterStatus.failed, errorMessage: e.toString()));
  //
  //   }
  //
  //
  //
  // }



  // FutureOr<void> _fetchVoterProfileData(
  //     FetchVoterProfileDataEvent event,
  //     Emitter<VoterState> emit,
  //     ) async {
  //   emit(state.copyWith(status: VoterStatus.voterProfileLoading));
  // }




  // Future<File> _downloadImage(String url) async {
  //   final response = await http.get(Uri.parse(url));
  //   final documentDirectory = await getApplicationDocumentsDirectory();
  //   final file = File('${documentDirectory.path}/temp_image.jpg');
  //   file.writeAsBytesSync(response.bodyBytes);
  //   return file;
  // }
  //
  // Future<bool> _isUrlAccessible(String url) async {
  //   try {
  //     final response = await Dio().head(url);
  //     return response.statusCode == 200;
  //   } catch (e) {
  //     return false;
  //   }
  // }
  //
  // Future<File> _resizeImage(File file, double maxSizeInBytes) async {
  //   final bytes = file.readAsBytesSync();
  //   final image = img.decodeImage(bytes)!;
  //
  //   double scale = 0.9;
  //   img.Image resizedImage = image;
  //   int currentSize;
  //
  //   do {
  //     final newWidth = (resizedImage.width * scale).toInt();
  //     final newHeight = (resizedImage.height * scale).toInt();
  //     resizedImage = img.copyResize(image, width: newWidth, height: newHeight);
  //     currentSize = img.encodeJpg(resizedImage, quality: 50).length;
  //     scale *= 0.9;
  //   } while (currentSize > maxSizeInBytes);
  //
  //   final tempDir = await getTemporaryDirectory();
  //   final resizedFile = File('${tempDir.path}/resized_image.png');
  //   resizedFile.writeAsBytesSync(img.encodeJpg(resizedImage, quality: 50));
  //   return resizedFile;
  // }
  //
  //
  // double _getFileSizeInMB(File file) {
  //   final bytes = file.readAsBytesSync().lengthInBytes;
  //   final sizeInMB = bytes / (1024 * 1024);
  //   return sizeInMB;
  // }
  //
  // FutureOr<void> _castVoteEvent(CastVoteEvent event, Emitter<VoterState> emit) async {
  //   emit(state.copyWith(status: VoterStatus.voteAdding));
  //
  //   print('Capturing image');
  //
  //   try {
  //     XFile? file = await imagePickerUtils.cameraCapture();
  //     if (file == null) {
  //       emit(state.copyWith(status: VoterStatus.failure, errorMessage: 'Please retake image'));
  //       return;
  //     }
  //
  //     File _personImage = File(file.path);
  //     final image1 = HiveBox().getValue(key: 'profileImageUrl');
  //     final image2 = _personImage;
  //
  //     print('Image Taken: $_personImage');
  //     print('Image Saved: $image1');
  //
  //     // Check if the image1 URL is accessible
  //     bool isImage1Accessible = await _isUrlAccessible(image1.toString());
  //     if (!isImage1Accessible) {
  //       print('Image URL is not accessible: $image1');
  //       emit(state.copyWith(status: VoterStatus.failure, errorMessage: 'Image URL is not accessible'));
  //       return;
  //     }
  //
  //     // Download and resize image1
  //     File downloadedImage1 = await _downloadImage(image1.toString());
  //     // double image1SizeInMB = _getFileSizeInMB(downloadedImage1);
  //     // print('Image1 size before resizing: ${image1SizeInMB.toStringAsFixed(2)} MB');
  //     //
  //     // downloadedImage1 = await _resizeImage(downloadedImage1, 1 * 1024 * 1024);
  //     // print('Image1 resized successfully.');
  //     // double image1SizeInMBAfterResizing = _getFileSizeInMB(downloadedImage1);
  //     // print('Image1 size before resizing: ${image1SizeInMBAfterResizing.toStringAsFixed(2)} MB');
  //     //
  //
  //     // Resize image2
  //     _personImage = await _resizeImage(_personImage, 2 * 1024 * 1024);
  //     print('Image2 resized successfully.');
  //     double image1SizeInMBAfterResizing = _getFileSizeInMB(_personImage);
  //     print('Image2 size after resizing: ${image1SizeInMBAfterResizing.toStringAsFixed(2)} MB');
  //
  //     final url = 'https://api-us.faceplusplus.com/facepp/v3/compare';
  //
  //     final api_key = 'aaetOepKARHVN8qcooadbLtRRmaq5teA';
  //     final api_secret = '-TJaGhe3CiooKX0-lb00FujV5istPlfg';
  //
  //     var formData = FormData.fromMap({
  //       'api_key': api_key,
  //       'api_secret': api_secret,
  //       'image_file1': await MultipartFile.fromFile(_personImage.path, filename: 'image1.png'),
  //       'image_file2': await MultipartFile.fromFile(_personImage.path, filename: file.name),
  //     });
  //
  //     final response = await Dio().post(url, data: formData);
  //
  //     if (response.statusCode == 200) {
  //       var map = response.data as Map<String, dynamic>;
  //       double confidence = map['confidence'];
  //       print('Success, $confidence');
  //
  //       if (confidence > 60) {
  //         print('Success, $confidence');
  //
  //         print('Saving data in firebase');
  //
  //         final cnic = HiveBox().getValue(key: 'cnic');
  //         final election = event.election;
  //         final String electionId = event.election.electionId;
  //         final CandidateModel selectedCandidate = event.selectedCandidate;
  //         final CollectionReference submittedElectionsCollection =
  //         FirebaseFirestore.instance.collection('submitted_elections');
  //
  //         // Upload candidate images and get their URLs
  //         final List<Map<String, dynamic>> candidatesData = [];
  //         for (var candidate in election.candidates) {
  //           String? imageUrl;
  //           if (candidate.image != null) {
  //             final imagePath = candidate.image?.path;
  //             if (imagePath!.contains('https')) {
  //               imageUrl = imagePath;
  //             } else {
  //               final storageRef = FirebaseStorage.instance
  //                   .ref()
  //                   .child('election_complete_candidate_images/${candidate.candidateId}');
  //               final uploadTask = await storageRef.putFile(candidate.image!);
  //               imageUrl = await uploadTask.ref.getDownloadURL();
  //             }
  //           }
  //
  //           candidatesData.add({
  //             'candidateId': candidate.candidateId,
  //             'name': candidate.name,
  //             'party': candidate.party,
  //             'designation': candidate.designation,
  //             'imageUrl': imageUrl,
  //           });
  //         }
  //
  //         // Get the current document snapshot
  //         final DocumentSnapshot docSnapshot =
  //         await submittedElectionsCollection.doc(electionId).get();
  //
  //         // Initialize the voters list and vote counts
  //         List<String> votersList = [];
  //         Map<String, int> voteCounts = {};
  //
  //         if (docSnapshot.exists) {
  //           // Document already exists, update the voters list and vote counts
  //           votersList = List<String>.from(docSnapshot.get('voters'));
  //           voteCounts = Map<String, int>.from(docSnapshot.get('voteCounts'));
  //         } else {
  //           // Document does not exist, initialize the voters list and vote counts
  //           votersList.add(cnic.toString());
  //           for (var candidate in election.candidates) {
  //             voteCounts[candidate.candidateId] = 0;
  //           }
  //         }
  //
  //         // Increment the vote count for the selected candidate
  //         voteCounts[selectedCandidate.candidateId] = (voteCounts[selectedCandidate.candidateId] ?? 0) + 1;
  //
  //         // Update the voters list
  //         if (!votersList.contains(cnic.toString())) {
  //           votersList.add(cnic.toString());
  //         }
  //
  //         // Update the document
  //         await submittedElectionsCollection.doc(electionId).set({
  //           'electionId': election.electionId,
  //           'title': election.title,
  //           'type': election.type,
  //           'date': election.date,
  //           'candidates': candidatesData,
  //           'voters': votersList,
  //           'voteCounts': voteCounts,
  //         }, SetOptions(merge: true));
  //
  //         emit(state.copyWith(status: VoterStatus.voteAdded));
  //       } else {
  //         print('Confidence is too low: $confidence');
  //         emit(state.copyWith(status: VoterStatus.faceMatchError, errorMessage: 'Face Did not match'));
  //       }
  //     } else {
  //       print('Error: ${response.statusCode}');
  //       emit(state.copyWith(status: VoterStatus.failure, errorMessage: '${response.statusCode}: $response'));
  //     }
  //   } on DioError catch (error) {
  //     print('DioError: ${error.message}');
  //     if (error.response?.statusCode == 400) {
  //       final errorMessage = error.response?.data['error_message'] ?? 'Unknown error';
  //       print('Error Message: $errorMessage');
  //       _handleErrorMessage(errorMessage);
  //     }
  //     emit(state.copyWith(status: VoterStatus.failure, errorMessage: error.message));
  //   } catch (error) {
  //     print('Error: $error');
  //     emit(state.copyWith(status: VoterStatus.failure, errorMessage: error.toString()));
  //   }
  // }
  //
  //



  //
  //
  Future<File> _downloadImage(String url) async {
    final response = await http.get(Uri.parse(url));
    final documentDirectory = await getApplicationDocumentsDirectory();
    final file = File('${documentDirectory.path}/temp_image.jpg');
    file.writeAsBytesSync(response.bodyBytes);
    return file;
  }

  Future<bool> _isUrlAccessible(String url) async {
    try {
      final response = await Dio().head(url);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<File> _resizeImage(File file, int maxSizeInBytes) async {
    final bytes = file.readAsBytesSync();
    final image = img.decodeImage(bytes)!;

    int currentSize = bytes.length;
    if (currentSize <= maxSizeInBytes) {
      return file;
    }

    double scale = 0.9;
    img.Image resizedImage = image;
    while (currentSize > maxSizeInBytes) {
      final newWidth = (resizedImage.width * scale).toInt();
      final newHeight = (resizedImage.height * scale).toInt();
      resizedImage = img.copyResize(image, width: newWidth, height: newHeight);
      currentSize = img.encodeJpg(resizedImage).length;
    }

    final tempDir = await getTemporaryDirectory();
    final resizedFile = File('${tempDir.path}/resized_image.jpg');
    resizedFile.writeAsBytesSync(img.encodeJpg(resizedImage, quality: 85));
    return resizedFile;
  }

  FutureOr<void> _castVoteEvent(CastVoteEvent event, Emitter<VoterState> emit) async {
    emit(state.copyWith(status: VoterStatus.voteAdding));

    print('Capturing image');

    try {
      XFile? file = await imagePickerUtils.cameraCapture();
      if (file == null) {
        emit(state.copyWith(status: VoterStatus.failure, errorMessage: 'Please retake image'));
        return;
      }

      File _personImage = File(file.path);
      final image1 = HiveBox().getValue(key: 'profileImageUrl');
      final image2 = _personImage;

      print('Image Taken: $_personImage');
      print('Image Saved: $image1');

      // Check if the image1 URL is accessible
      bool isImage1Accessible = await _isUrlAccessible(image1.toString());
      if (!isImage1Accessible) {
        print('Image URL is not accessible: $image1');
        emit(state.copyWith(status: VoterStatus.failure, errorMessage: 'Image Url is not accessible'));
        return;
      }

      // Download the image1 to check its size
      File downloadedImage1 = await _downloadImage(image1.toString());
      int imageSize1 = await downloadedImage1.length();

      // Check if image1 size exceeds 2MB and resize if necessary
      if (imageSize1 > 2 * 1024 * 1024) { // 2MB in bytes
        print('Image1 file size is too large: $imageSize1 bytes. Resizing...');
        downloadedImage1 = await _resizeImage(downloadedImage1, 2 * 1024 * 1024);
        print('Image1 resized successfully.');
      }

      // Check if image2 size exceeds 2MB and resize if necessary
      int imageSize2 = await _personImage.length();
      if (imageSize2 > 2 * 1024 * 1024) { // 2MB in bytes
        print('Image2 file size is too large: $imageSize2 bytes. Resizing...');
        _personImage = await _resizeImage(_personImage, 2 * 1024 * 1024);
        print('Image2 resized successfully.');
      }

      final url = 'https://api-us.faceplusplus.com/facepp/v3/compare';

      final api_key = 'aaetOepKARHVN8qcooadbLtRRmaq5teA';
      final api_secret = '-TJaGhe3CiooKX0-lb00FujV5istPlfg';


      int resizedImage1Size = await downloadedImage1.length();
      if (resizedImage1Size > 2 * 1024 * 1024) { // 2MB in bytes
        print('Resizing image1...');
        downloadedImage1 = await _resizeImage(downloadedImage1, 2 * 1024 * 1024);
        print('Image1 resized successfully.');
      }

      var formData = FormData.fromMap({
        'api_key': api_key,
        'api_secret': api_secret,
        'image_file1': await MultipartFile.fromFile(downloadedImage1.path, filename: 'image1.jpg'),
        'image_file2': await MultipartFile.fromFile(_personImage.path, filename: file.name),
      });

      final response = await Dio().post(url, data: formData);

      if (response.statusCode == 200) {
        var map = response.data as Map<String, dynamic>;
        double confidence = map['confidence'];
        print('Success, $confidence');

        if (confidence > 60) {
          print('Success, $confidence');

          print('Saving data in firebase');

          final cnic = HiveBox().getValue(key: 'cnic');
          final election = event.election;
          final String electionId = event.election.electionId;
          final CandidateModel selectedCandidate = event.selectedCandidate;
          final CollectionReference submittedElectionsCollection =
          FirebaseFirestore.instance.collection('submitted_elections');

          // Upload candidate images and get their URLs
          final List<Map<String, dynamic>> candidatesData = [];
          for (var candidate in election.candidates) {
            String? imageUrl;
            if (candidate.image != null) {
              final imagePath = candidate.image?.path;
              if (imagePath!.contains('https')) {
                imageUrl = imagePath;
              } else {
                final storageRef = FirebaseStorage.instance
                    .ref()
                    .child('election_complete_candidate_images/${candidate.candidateId}');
                final uploadTask = await storageRef.putFile(candidate.image!);
                imageUrl = await uploadTask.ref.getDownloadURL();
              }
            }

            candidatesData.add({
              'candidateId': candidate.candidateId,
              'name': candidate.name,
              'party': candidate.party,
              'designation': candidate.designation,
              'imageUrl': imageUrl,
            });
          }

          // Get the current document snapshot
          final DocumentSnapshot docSnapshot =
          await submittedElectionsCollection.doc(electionId).get();

          // Initialize the voters list and vote counts
          List<String> votersList = [];
          Map<String, int> voteCounts = {};

          if (docSnapshot.exists) {
            // Document already exists, update the voters list and vote counts
            votersList = List<String>.from(docSnapshot.get('voters'));
            voteCounts = Map<String, int>.from(docSnapshot.get('voteCounts'));
          } else {
            // Document does not exist, initialize the voters list and vote counts
            votersList.add(cnic.toString());
            for (var candidate in election.candidates) {
              voteCounts[candidate.candidateId] = 0;
            }
          }

          // Increment the vote count for the selected candidate
          voteCounts[selectedCandidate.candidateId] = (voteCounts[selectedCandidate.candidateId] ?? 0) + 1;

          // Update the voters list
          if (!votersList.contains(cnic.toString())) {
            votersList.add(cnic.toString());
          }

          // Update the document
          await submittedElectionsCollection.doc(electionId).set({
            'electionId': election.electionId,
            'title': election.title,
            'type': election.type,
            'date': election.date,
            'candidates': candidatesData,
            'voters': votersList,
            'voteCounts': voteCounts,
          }, SetOptions(merge: true));

          emit(state.copyWith(status: VoterStatus.voteAdded));
        } else {
          print('Confidence is too low: $confidence');
          emit(state.copyWith(status: VoterStatus.faceMatchError, errorMessage: 'Face Did not match'));
        }
      }
      else {
        print('Error: ${response.statusCode}');
        emit(state.copyWith(status: VoterStatus.failure,errorMessage: '${response.statusCode}: $response'), );
      }
    } on DioError catch (error) {
      print('DioError: ${error.message}');
      if (error.response?.statusCode == 400) {
        final errorMessage = error.response?.data['error_message'] ?? 'Unknown error';
        print('Error Message: $errorMessage');
        _handleErrorMessage(errorMessage);
      }
      emit(state.copyWith(status: VoterStatus.failure, errorMessage: error.message));
    } catch (error) {
      print('Error: $error');
      emit(state.copyWith(status: VoterStatus.failure, errorMessage: error.toString()));
    }
  }

  void _handleErrorMessage(String errorMessage) {
    if (errorMessage.contains('INVALID_FACE_TOKEN')) {
      print('Face token not found.');
    } else if (errorMessage.contains('IMAGE_ERROR_UNSUPPORTED_FORMAT')) {
      print('The image format is unsupported or the file is damaged.');
    } else if (errorMessage.contains('INVALID_IMAGE_SIZE')) {
      print('The size of the uploaded image does not meet the requirement.');
    } else if (errorMessage.contains('INVALID_IMAGE_URL')) {
      print('Failed downloading image from URL. The image URL is wrong or invalid.');
    } else if (errorMessage.contains('IMAGE_FILE_TOO_LARGE')) {
      print('The image file is too large. The API requires image file size to be no larger than 2 MB.');
    } else if (errorMessage.contains('IMAGE_DOWNLOAD_TIMEOUT')) {
      print('Image download timeout.');
    } else {
      print('An unknown error occurred.');
    }
  }




  FutureOr<void> _fetchVoterProfileData(FetchVoterProfileDataEvent event, Emitter<VoterState> emit) async {

    print('FETCHING VOTER DATA');

    emit(state.copyWith(status: VoterStatus.voterProfileLoading));

    SharedPreferences prefs = await SharedPreferences.getInstance();
    final  userId = prefs.getString(STR_USER_ID);

    final DocumentSnapshot voterProfileDoc = await FirebaseFirestore.instance
        .collection('voter_profile')
        .doc(userId)
        .get();

    if (voterProfileDoc.exists) {

      final VoterProfile voterProfile = VoterProfile.fromJson(voterProfileDoc.data() as Map<String, dynamic>);

      HiveBox().setValue(key: 'name', value: voterProfile.name);
      HiveBox().setValue(key: 'email', value: voterProfile.email);
      HiveBox().setValue(key: 'cnic', value: voterProfile.cnic);
      HiveBox().setValue(key: 'profileImageUrl', value: voterProfile.profileImageUrl);

      emit(state.copyWith(voterProfile: voterProfile, status: VoterStatus.voterProfileLoaded));
    } else {

      emit(state.copyWith(
        status: VoterStatus.failed,
        errorMessage: 'Voter Profile data not found',
      ));
    }

    try {

    } catch (e) {
      // Error occurred during data fetching, emit failure status
      emit(state.copyWith(
        status: VoterStatus.failed,
        errorMessage: e.toString(),
      ));
    }
  }

  FutureOr<void> logoutEvent(LogoutVoterEvent event, Emitter<VoterState> emit) async {
    try {
      // Sign out user from Firebase Authentication
      await FirebaseAuth.instance.signOut();

      // Clear shared preferences
      clearUserData();

      // Emit success status
      emit(state.copyWith(
        status: VoterStatus.loggedOut,
        role: 'default', // Set role to default user
      ));
    } catch (e) {
      // Error occurred during logout process, emit failure status
      emit(state.copyWith(
        status: VoterStatus.failed,
        errorMessage: e.toString(),
      ));
    }
  }




}

Future<String> _getUserIDFromPreferences() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString(STR_USER_ID) ?? ''; // Return user ID from SharedPreferences
}

Future<void> clearUserData() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.clear(); // Clear all data in shared preferences
}