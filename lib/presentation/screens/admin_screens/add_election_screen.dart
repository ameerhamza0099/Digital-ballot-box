import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:voting_system/blocs/admin_bloc/admin_bloc.dart';
import 'package:voting_system/helper/resources/dimension_resources.dart';

import '../../../dataProvider/models/election_model.dart';
import '../../../helper/utils/snack_bar_utils.dart';

class AddElectionScreen extends StatefulWidget {
  @override
  _AddElectionScreenState createState() => _AddElectionScreenState();
}

class _AddElectionScreenState extends State<AddElectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _candidateFormKey = GlobalKey<FormState>();

  final Uuid _uuid = Uuid();
  late String _electionTitle;
  late String _electionType;
  DateTime _selectedDate = DateTime.now();
  List<CandidateModel> _candidates = [];

  TextEditingController _nameController = TextEditingController();
  TextEditingController _partyController = TextEditingController();
  TextEditingController _designationController = TextEditingController();
  File? _selectedImage;




  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2025),
    );
    if (picked != null) {
      if (picked.isBefore(DateTime.now())) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(Dim.D_20),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Dim.D_8)
          ),
          padding: EdgeInsets.all(Dim.D_20),
          backgroundColor: Colors.redAccent,
          content: Text('Please select a present or future date'),
        ));
      } else {
        setState(() {
          _selectedDate = picked;
        });
      }
    }
  }



  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source, imageQuality: 50);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _showImagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('Gallery'),
                onTap: () {
                  _pickImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_camera),
                title: Text('Camera'),
                onTap: () {
                  _pickImage(ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _addCandidate() {
    setState(() {
      _candidates.add(CandidateModel(
        candidateId: _uuid.v1(),
        name: _nameController.text,
        party: _partyController.text,
        designation: _designationController.text,
        image: _selectedImage,
      ));
      _nameController.clear();
      _partyController.clear();
      _designationController.clear();
      _selectedImage = null;
    });
  }

  void _saveElection() {
    final newElection = ElectionModel(
      electionId: _uuid.v4(),
      // Generate a unique ID
      title: _electionTitle,
      type: _electionType,
      date: DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
      ),
      candidates: _candidates,
    );

    BlocProvider.of<AdminBloc>(context)
        .add(AddElectionEvent(election: newElection));

    // Implement saving logic here
    print(
        'Election saved: ${newElection.title}, ID: ${newElection.electionId}, with ${newElection.candidates.length} candidates');
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminBloc, AdminState>(
      listener: (context, state) {

        if (state.status == AdminStatus.failed) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating, // Set behavior to floating
            margin: EdgeInsets.all(Dim.D_20),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dim.D_8)
            ),
            padding: EdgeInsets.all(Dim.D_20),
            backgroundColor: Colors.red,
            content: Text(
              state.errorMessage,
              style: TextStyle(
                color: Colors.white,
              ),
            ),));

        }

        if(state.status == AdminStatus.electionAdded){

          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating, // Set behavior to floating
            margin: EdgeInsets.all(Dim.D_20),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dim.D_8)
            ),
            padding: EdgeInsets.all(Dim.D_20),
            backgroundColor: Colors.green,
            content: Text('Election Added Successfully'),
          ));
          Navigator.pop(context);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text('Add Election'),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Election Title',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter Election Title';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        _electionTitle = value;
                      });
                    },
                  ),
                  SizedBox(height: 20),
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Election Type',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter Election type';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        _electionType = value;
                      });
                    },
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Icon(Icons.calendar_today),
                      SizedBox(width: 10),
                      Text('Election Date:'),
                      SizedBox(width: 10),
                      TextButton(
                        onPressed: () => _selectDate(context),
                        child: Text(
                          '${_selectedDate.year}-${_selectedDate.month}-${_selectedDate.day}',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: Dim.D_15),
                        ),
                      ),

                    ],
                  ),

                  SizedBox(height: 20),
                  Text(
                    'Candidates:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 10),
                  ListView.builder(
                    shrinkWrap: true,
                    itemCount: _candidates.length,
                    itemBuilder: (context, index) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.only(
                            left: 15.0,
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: _candidates[index].image != null
                                ? ClipOval(
                                    child: Image.file(
                                      _candidates[index].image!,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Container(
                              width: Dim.D_50,
                              height: Dim.D_50,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white),
                              ),
                              child: ClipOval(
                                child: Center(
                                    child: Icon(Icons.person,
                                        size: 30, color: Colors.white)),
                              ),
                            ),
                            title: Text(_candidates[index].name, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: Dim.D_25),),
                            subtitle: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_candidates[index].party, style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: Dim.D_20),),
                                Text(_candidates[index].designation, style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: Dim.D_16)),
                              ],
                            ),
                            trailing: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _candidates.removeAt(index);
                                  });
                                },
                                icon: Icon(
                                  Icons.cancel,
                                  color: Colors.white,
                                  size: Dim.D_25,
                                )),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Dim.D_12),
                      border: Border.all(
                          color: Colors.deepPurpleAccent.shade200,
                          width: Dim.D_2),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Add Candidate:',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: Dim.D_20,
                                    decoration: TextDecoration.underline),
                              ),
                              InkWell(
                                onTap: () => _showImagePicker(context),
                                child: Container(
                                  width: Dim.D_80,
                                  height: Dim.D_80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.grey),
                                  ),
                                  child: ClipOval(
                                    child: (_selectedImage == null)
                                        ? Center(
                                            child: Icon(Icons.camera_alt,
                                                size: 40, color: Colors.grey))
                                        : Image.file(_selectedImage!,
                                            fit: BoxFit.cover),
                                  ),
                                ),
                              )
                            ],
                          ),
                          Form(
                            key: _candidateFormKey,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _nameController,
                                  decoration: InputDecoration(
                                    labelText: 'Candidate Name',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter Candidate Name';
                                    }
                                    return null;
                                  },
                                ),
                                TextFormField(
                                  controller: _partyController,
                                  decoration: InputDecoration(
                                    labelText: 'Party',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter Candidate Party';
                                    }
                                    return null;
                                  },
                                ),
                                TextFormField(
                                  controller: _designationController,
                                  decoration: InputDecoration(
                                    labelText: 'Designation',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter Candidate Designation';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: Dim.D_20,
                          ),
                          InkWell(
                            onTap: () {
                              if (_candidateFormKey.currentState!.validate()) {
                                _addCandidate();
                              }
                            },
                            child: Container(
                              height: Dim.D_50,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.deepPurple.shade600,
                                    Colors.blueAccent,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(Dim.D_12),
                              ),
                              child: Center(
                                child: const Text(
                                  'Add Candidate',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: Dim.D_20,
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20),


                  InkWell(
                    onTap: () {
                      if (_candidates.isEmpty) {
                        CustomSnackBar.show(
                          context,
                          message: 'Please add candidates',
                          backgroundColor: Colors.redAccent,
                        );


                        return;
                      } else if (_candidates.isNotEmpty && _candidates.length < 2) {

                        CustomSnackBar.show(
                          context,
                          message: 'There should be more than 1 candidate',
                          backgroundColor: Colors.redAccent,
                        );



                        return;
                      }else if (state.status == AdminStatus.electionAdding) {
                        CustomSnackBar.show(
                          context,
                          message: 'Processing... Please Wait',
                          backgroundColor: Colors.redAccent,
                        );

                        return;
                      }else if (_candidates.isNotEmpty &&
                          _formKey.currentState!.validate() && _candidates.length > 1 && state.status != AdminStatus.electionAdding) {
                        _saveElection();
                      }
                    },
                    child: Container(
                      height: Dim.D_50,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.deepPurple.shade600,
                            Colors.blueAccent,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(Dim.D_12),
                      ),
                      child: Center(
                        child: (state.status == AdminStatus.electionAdding)
                            ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                            : const Text(
                          'Save Election',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: Dim.D_20,
                              fontWeight: FontWeight.w500
                          ),
                        ),
                      ),
                    ),
                  ),

                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
