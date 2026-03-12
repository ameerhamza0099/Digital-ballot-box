part of 'admin_bloc.dart';

abstract class AdminEvent {}

class AddElectionEvent extends AdminEvent {
  final ElectionModel election;

  AddElectionEvent({required this.election});

}

class UpdateElectionEvent extends AdminEvent {
  final ElectionModel election;

  UpdateElectionEvent({required this.election});

}





class FetchRegisteredVotersEvent extends AdminEvent {}

class FetchUpcomingElectionsEvent extends AdminEvent {}

class DeleteElectionEvent extends AdminEvent {
  final String electionId;

  DeleteElectionEvent({required this.electionId});
}

class DeleteVoterEvent extends AdminEvent {
  final String voterCnic;

  DeleteVoterEvent({required this.voterCnic});
}


class FetchAllSubmittedElections extends AdminEvent {}

class LogoutAdminEvent extends AdminEvent {}