part of 'voter_bloc.dart';

abstract class VoterEvent {}

class FetchVoterProfileStatusEvent extends VoterEvent {}


class SelectVoterImageEvent extends VoterEvent {}

class AddVoterProfileEvent extends VoterEvent  {
  final String name;
  final String email;
  final String cnic;
  final String profileImageUrl;

  AddVoterProfileEvent({
    required this.name,
    required this.email,
    required this.cnic,
    required this.profileImageUrl
  });

  @override
  List<Object?> get props => [name, email, cnic, profileImageUrl];
}

class FetchVoterProfileDataEvent extends VoterEvent {}

class FetchElectionsEvent extends VoterEvent {}

class CastVoteEvent extends VoterEvent {
  final ElectionModel election;
  final CandidateModel selectedCandidate;

  CastVoteEvent({required this.election, required this.selectedCandidate});

}

class CheckVoterVoteCastStatusEvent extends VoterEvent {
  final ElectionModel election;

  CheckVoterVoteCastStatusEvent({required this.election});

}


class LogoutVoterEvent extends VoterEvent {}



