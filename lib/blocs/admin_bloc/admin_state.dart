part of 'admin_bloc.dart';


enum AdminStatus{
  initial,
  loading,
  success,
  failed,
  error,
  electionAdding,
  electionAdded,
  electionUpdating,
  electionUpdated,
  electionFetching,
  electionFetched,
  electionDeleting,
  electionDeleted,
  voterFetching,
  voterFetched,
  registeredVotersFetching,
  registeredVotersFetched,
  voterDeleting,
  voterDeleted,
  submittedElectionsFetching,
  submittedElectionsFetched,


}


@immutable
class AdminState extends Equatable {

  final AdminStatus status;
  final List<ElectionModel> elections;
  final List<SubmittedElectionModel> submittedElections;
  final List<VoterModel> voters;
  final List<VoterProfile> voterProfiles;
  final String errorMessage;

  AdminState({
    this.status=AdminStatus.initial,
    this.elections = const [],
    this.submittedElections = const [],
    this.voters = const [],
    this.voterProfiles = const [],
    this.errorMessage = '',
  });
  @override
  List<Object> get props => [
    status,
    elections,
    submittedElections,
    voters,
    voterProfiles,
    errorMessage,
  ];


  AdminState copyWith ({
    AdminStatus? status,
    List<ElectionModel>? elections,
    List<SubmittedElectionModel>? submittedElections,
    List<VoterModel>? voters,
    List<VoterProfile>? voterProfiles,
    String? errorMessage,
  }) {
    return AdminState(
      status: status ?? this.status,
      elections: elections ?? this.elections,
      submittedElections: submittedElections ?? this.submittedElections,
        voters: voters ?? this.voters,
        voterProfiles: voterProfiles ?? this.voterProfiles,
        errorMessage: errorMessage ?? this.errorMessage,
    );
  }



}


