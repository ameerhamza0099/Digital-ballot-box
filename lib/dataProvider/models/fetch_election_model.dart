
class FetchCandidateModel {
  final String candidateId;
  final String name;
  final String party;
  final String designation;
  final String imageUrl;

  FetchCandidateModel({required this.candidateId, required this.name, required this.party, required this.designation, required this.imageUrl});
}

class FetchElectionModel {
  final String electionId;
  final String title;
  final String type;
  final DateTime date;
  final List<FetchCandidateModel> candidates;

  FetchElectionModel({required this.electionId, required this.title, required this.type, required this.date, required this.candidates});
}