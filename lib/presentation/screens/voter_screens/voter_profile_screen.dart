import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voting_system/helper/resources/dimension_resources.dart';

import '../../../blocs/voter_bloc/voter_bloc.dart';

class VoterProfileScreen extends StatefulWidget {
  @override
  State<VoterProfileScreen> createState() => _VoterProfileScreenState();
}

class _VoterProfileScreenState extends State<VoterProfileScreen> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<VoterBloc>(context).add(FetchVoterProfileDataEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<VoterBloc, VoterState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        final voterProfile = state.voterProfile;
        return Scaffold(
          appBar: AppBar(
            title: Text('Profile'),
          ),
          body: Padding(
            padding: EdgeInsets.all(Dim.D_20),
            child: (state.status == VoterStatus.voterProfileLoading)
                ? Center(
                    child: CircularProgressIndicator(
                      color: Colors.deepPurple,
                    ),
                  )
                : (state.status == VoterStatus.voterProfileLoaded &&
                        state.voterProfile != null)
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Center(
                            child: CachedNetworkImage(
                              imageUrl: voterProfile!.profileImageUrl,
                              imageBuilder: (context, imageProvider) =>
                                  Container(
                                width: 150,
                                height: 150,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  image: DecorationImage(
                                    image: imageProvider,
                                    fit: BoxFit.cover,
                                    // colorFilter:
                                    // ColorFilter.mode(Colors.red, BlendMode.colorBurn)
                                  ),
                                ),
                              ),
                              placeholder: (context, url) =>
                                  CircularProgressIndicator(),
                              errorWidget: (context, url, error) =>
                                  Icon(Icons.error),
                            ),
                            // Container(
                            //   height: Dim.D_120,
                            //   width: Dim.D_120,
                            //   decoration: BoxDecoration(
                            //     shape: BoxShape.circle,
                            //     image: DecorationImage(
                            //       image: NetworkImage(voterProfile!.profileImageUrl),
                            //       fit: BoxFit.cover,
                            //     ),
                            //   ),
                            //),
                          ),
                          SizedBox(height: Dim.D_20),
                          Text(
                            'Name: ${voterProfile.name}',
                            style: TextStyle(fontSize: 18),
                          ),
                          Text(
                            'Email: ${voterProfile.email}',
                            style: TextStyle(fontSize: 18),
                          ),
                          Text(
                            'CNIC: ${voterProfile.cnic}',
                            style: TextStyle(fontSize: 18),
                          ),
                          // Add more profile information as needed
                        ],
                      )
                    : SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
