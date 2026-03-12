part of 'voter_bloc.dart';

enum VoterStatus{
  initial,
  loading,
  success,
  error,
  failed,
  failure,

  voterDataLoading,
  voterDataLoaded,
  voterProfileFetching,
  voterProfileFetched,

  voterProfileLoading,
  voterProfileLoaded,


  voterProfileAdding,
  voterProfileAdded,

  readingVoterImage,

  electionFetching,
  electionFetched,

  voteAdding,
  voteAdded,
  faceMatchError,


  voteCastStatusChecking,
  voteCastNotFound,
  voteCastFound,

  loggedOut,

}

enum VoterProfileStatus  {
  initial,
  voterProfileExists,
  voterProfileDoesNotExist,
}

enum ProfileImageStatus {
  initial,
  verified,
  unverified,
}



@immutable
class VoterState extends Equatable {

  final VoterProfileStatus profileStatus;
  final VoterStatus status;
  final ProfileImageStatus profileImageStatus;
  final String errorMessage;
  final VoterModel? voterData;
  final VoterProfile? voterProfile;
  final String email, name, cnic, profileImage;
  final String profileImageUrl;
  
  final XFile? voterImage;
  final String role;

  final bool readingImage;
  final List<ElectionModel> elections;
  final bool voteExistsStatus;



  VoterState({
    this.profileStatus = VoterProfileStatus.initial,
    this.status =VoterStatus.initial,
    this.profileImageStatus = ProfileImageStatus.initial,
    this.voterData,
    this.voterProfile,
    this.errorMessage = '',
    this.email = '',
    this.name ='',
    this.cnic = '',
    this.profileImage = '',
    this.profileImageUrl='',
    this.voterImage,
    this.role = '',
    this.readingImage = false,
    this.elections = const [],
    this.voteExistsStatus = false,
});
  @override
  List<Object?> get props => [
    profileStatus,
    status,
    profileImageStatus,
    voterData,
    voterProfile,
    errorMessage,
    email,
    name,
    cnic,
    profileImage,
    profileImageUrl,
    voterImage,
    role,
    readingImage,
    elections,
    voteExistsStatus,


  ];

  VoterState copyWith ({
    VoterProfileStatus? profileStatus,
    VoterStatus? status,
    ProfileImageStatus? profileImageStatus,
    VoterModel? voterData,
    VoterProfile? voterProfile,
    String? errorMessage,
    String? email, name, cnic, profileImage,
    String? profileImageUrl,
    XFile? voterImage,
    String? role,
    bool? readingImage,
    List<ElectionModel>? elections,
    bool? voteExistsStatus,
}) {
    return VoterState(
      profileStatus: profileStatus ?? this.profileStatus,
      status: status ?? this.status,
      profileImageStatus: profileImageStatus ?? this.profileImageStatus,
      voterData: voterData ?? this.voterData,
      voterProfile: voterProfile ?? this.voterProfile,
      errorMessage: errorMessage ?? this.errorMessage,
      email: email ?? this.email,
      name: name ?? this.name,
      cnic: cnic ?? this.cnic,
      profileImage: profileImage ?? this.profileImage,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
        voterImage: voterImage ?? this.voterImage,
        role : role ?? this.role,
      readingImage: readingImage ?? this.readingImage,
      elections:  elections ?? this.elections,
      voteExistsStatus: voteExistsStatus ?? this.voteExistsStatus,

    );
  }

}

