
import 'election_model.dart';

class SubmittedElectionModel {
  final String electionId;
  final String title;
  final String type;
  final DateTime date;
  final List<CandidateModel> candidates;
  final Map<String, int> voteCounts;
  final List<String> voters;

  SubmittedElectionModel({
    required this.electionId,
    required this.title,
    required this.type,
    required this.date,
    required this.candidates,
    required this.voteCounts,
    required this.voters,
  });
}