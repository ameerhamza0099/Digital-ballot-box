

import 'dart:io';

class CandidateModel {
  final String candidateId;
  final String name;
  final String party;
  final String designation;
  final File? image;

  CandidateModel({required this.candidateId, required this.name, required this.party, required this.designation, this.image});
}

class ElectionModel {
  final String electionId;
  final String title;
  final String type;
  final DateTime date;
  final List<CandidateModel> candidates;

  ElectionModel({required this.electionId, required this.title, required this.type, required this.date, required this.candidates});
}