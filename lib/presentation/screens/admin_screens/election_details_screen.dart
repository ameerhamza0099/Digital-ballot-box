import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:voting_system/presentation/widgets/custom_progress_hud.dart';

import '../../../blocs/admin_bloc/admin_bloc.dart';
import '../../../dataProvider/models/election_model.dart';
import '../../../helper/extensions/integer_extensions.dart';
import '../../../helper/resources/dimension_resources.dart';
import '../../../helper/utils/snack_bar_utils.dart';

class ElectionDetailsScreen extends StatefulWidget {

  final ElectionModel election;

  const ElectionDetailsScreen({super.key, required this.election});

  @override
  State<ElectionDetailsScreen> createState() => _ElectionDetailsScreenState();
}

class _ElectionDetailsScreenState extends State<ElectionDetailsScreen> {


  late final ElectionModel election;
  bool isEditing = false;


  final _formKey = GlobalKey<FormState>();
  final _candidateFormKey = GlobalKey<FormState>();

  final Uuid _uuid = Uuid();
  late String _electionTitle;
  late String _electionType;
  DateTime _selectedDate = DateTime.now();
  List<CandidateModel> _candidates = [];


  TextEditingController _electionTitleController = TextEditingController();
  TextEditingController _electionTypeController = TextEditingController();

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

        CustomSnackBar.show(
          context,
          message: 'Please select a present or future date',
          backgroundColor: Colors.redAccent,
        );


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
      electionId: election.electionId,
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
        .add(UpdateElectionEvent(election: newElection));

    // Implement saving logic here
    print(
        'Election saved: ${newElection.title}, ID: ${newElection.electionId}, with ${newElection.candidates.length} candidates');
  }

  @override
  void initState(){
    super.initState();
    election = widget.election;
    _electionTitle = election.title;
    _electionType = election.type;
    _selectedDate = election.date;
    _candidates = election.candidates;

    _electionTitleController = TextEditingController(text:election.title);
    _electionTypeController = TextEditingController(text:election.type);

  }


  @override
  Widget build(BuildContext context) {

    final screenWidth = MediaQuery.of(context).size.width;


    return BlocConsumer<AdminBloc, AdminState>(
  listener: (context, state) {

    if(state.status == AdminStatus.electionDeleted) {

      CustomSnackBar.show(
        context,
        message: 'Election Deleted Successfully',
        backgroundColor: Colors.green,
      );


      Navigator.pop(context);
    }

    if(state.status == AdminStatus.electionUpdated) {

      CustomSnackBar.show(
        context,
        message: 'Election Updated Successfully',
        backgroundColor: Colors.green,
      );


      Navigator.pop(context);
    }


    if (state.status == AdminStatus.failed) {

      CustomSnackBar.show(
        context,
        message: state.errorMessage,
        backgroundColor: Colors.redAccent,
      );


    }


  },
  builder: (context, state) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Election Details'),
        actions: [
          if (!isEditing)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'Edit') {


                  showDialog(
                    context: context,
                    builder: (_) {
                      return AlertDialog(
                        title: Text('Confirm Editing'),
                        content: Text('Are you sure you want to edit this election?\nChanges cannot be reveresed'),
                        actions: [
                          TextButton(
                            child: Text('Cancel'),
                            onPressed: () {
                              Navigator.of(context).pop(false);
                            },
                          ),
                          TextButton(
                            child: Text('Edit'),
                            onPressed: () {
                              Navigator.of(context).pop(true);
                              setState(() {
                                isEditing = true;
                              });
                            },
                          ),
                        ],
                      );
                    },
                  );

                  // setState(() {
                  //   isEditing = true;
                  // });
                } else if (value == 'Delete') {

                  final AdminBloc adminBloc = AdminBloc();


                  showDialog(
                    context: context,
                    builder: (_) {
                      return BlocProvider.value(
                        value: adminBloc,
                        child: AlertDialog(
                          title: Text('Confirm Deletion'),
                          content: Text('Are you sure you want to delete this Test?'),
                          actions: [
                            TextButton(
                              child: Text('Cancel'),
                              onPressed: () {
                                Navigator.of(context).pop(false);
                              },
                            ),
                            TextButton(
                              child: Text('Delete'),
                              onPressed: () {
                                Navigator.of(context).pop(true);
                                context.read<AdminBloc>().add(DeleteElectionEvent(electionId: election.electionId));
                                // context.read<AdminBloc>().add(DeleteStudent(student: student));
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );

                  // context.read<AdminBloc>().add(DeleteElectionEvent(electionId: election.electionId));

                }
              },
              itemBuilder: (BuildContext context) {
                return ['Edit', 'Delete'].map((String choice) {
                  return PopupMenuItem<String>(
                    value: choice,
                    child: Text(choice),
                  );
                }).toList();
              },
            ),
        ],
      ),

      body: CustomProgressHUD(
        inAsyncCall: state.status == AdminStatus.electionDeleting || state.status == AdminStatus.electionUpdating,
        child: (isEditing == false)
            ? Padding(
              padding: const EdgeInsets.all(Dim.D_20),
              child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
              Text(election.title, style: TextStyle(color: Colors.black87, fontSize: Dim.D_30),),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(election.type, style: TextStyle(color: Colors.grey, fontSize: Dim.D_20),),
                  Text(formatDateToString(election.date), style: TextStyle(color: Colors.grey, fontSize: Dim.D_20),),
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Divider(color: Colors.grey, thickness: 1,),
              ),

              Text('Candidates :', style: TextStyle(color: Colors.grey, fontSize: Dim.D_20),),

              Expanded(
                child: ListView.builder(
                  itemCount: election.candidates.length,
                    shrinkWrap: true,
                    physics: BouncingScrollPhysics(),
                    itemBuilder: (context, index){

                    final candidate = election.candidates[index];
                    final imagePath = candidate.image?.path;

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: 15.0,
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: candidate.image != null
                            ? ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: imagePath ?? '',
                            imageBuilder: (context, imageProvider) => Container(
                              width: 60,
                                height: 60,
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                    image: imageProvider,
                                    fit: BoxFit.cover,
                                    // colorFilter:
                                    // ColorFilter.mode(Colors.red, BlendMode.colorBurn)
                                ),
                              ),
                            ),
                            placeholder: (context, url) => CircularProgressIndicator(),
                            errorWidget: (context, url, error) => Icon(Icons.error),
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
                        title: Text(candidate.name, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: Dim.D_25),),
                        subtitle: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(candidate.party, style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: Dim.D_20),),
                            Text(candidate.designation, style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: Dim.D_16)),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              )


                        ],
                      ),
            ) :
        SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _electionTitleController,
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

                    print('UPDATED ELECTION TITLE: $_electionTitle');
                  },
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _electionTypeController,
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
                Container(
                  height: screenWidth*0.9,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dim.D_8),
                    border: Border.all(color: Colors.deepPurpleAccent)
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _candidates.length,
                      itemBuilder: (context, index) {

                        final candidate = _candidates[index];
                        final imagePath = candidate.image?.path;

                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              left: 15.0,
                            ),
                            child: ListTile(



                              contentPadding: EdgeInsets.zero,
                              leading: _candidates[index].image != null
                                  ? ClipOval(
                                child: (imagePath!.contains('http')) ?  CachedNetworkImage(
                                  imageUrl: imagePath ?? '',
                                  imageBuilder: (context, imageProvider) => Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      image: DecorationImage(
                                          image: imageProvider,
                                          fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  placeholder: (context, url) => CircularProgressIndicator(),
                                  errorWidget: (context, url, error) => Icon(Icons.error),
                                ) : Image.file(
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
                  ),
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
                    }else if (_candidates.isNotEmpty &&
                        _formKey.currentState!.validate() && _candidates.length > 1) {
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
      ),

    );
  },
);
  }
}
