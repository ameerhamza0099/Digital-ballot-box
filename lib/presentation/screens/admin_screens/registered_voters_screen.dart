import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voting_system/presentation/widgets/custom_progress_hud.dart';

import '../../../blocs/admin_bloc/admin_bloc.dart';
import '../../../dataProvider/models/voter_profile.dart';
import '../../../helper/extensions/integer_extensions.dart';
import '../../../helper/resources/dimension_resources.dart';
import '../../../helper/utils/snack_bar_utils.dart';
import '../../routes/routes.dart';

class RegisteredVotersScreen extends StatefulWidget {
  const RegisteredVotersScreen({super.key});

  @override
  State<RegisteredVotersScreen> createState() => _RegisteredVotersScreenState();
}

class _RegisteredVotersScreenState extends State<RegisteredVotersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    BlocProvider.of<AdminBloc>(context).add(FetchRegisteredVotersEvent());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminBloc, AdminState>(
      listener: (context, state) {
        if (state.status == AdminStatus.voterDeleted) {
          CustomSnackBar.show(
            context,
            message: 'Voter Deleted Successfully',
            backgroundColor: Colors.green,
          );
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
        return CustomProgressHUD(
          inAsyncCall: state.status == AdminStatus.voterDeleting,
          child: Scaffold(
            appBar: AppBar(
              title: Text('Registered Voters'),
              bottom: TabBar(
                controller: _tabController,
                labelStyle: TextStyle(
                    color: Colors.white
                ),
                unselectedLabelStyle: TextStyle(
                    color: Colors.grey
                ),
                tabs: [
                  Tab(text: 'Verified Voters'),
                  Tab(text: 'Unverified Voters'),
                ],
              ),
            ),
            body: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Manage Voters', style: TextStyle(color: Colors.black87, fontSize: Dim.D_30)),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Divider(color: Colors.grey, thickness: 2),
                  ),
                  if (state.status == AdminStatus.registeredVotersFetching)
                    Padding(
                      padding: const EdgeInsets.only(top: 50),
                      child: Center(
                        child: Column(
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 20),
                            Text('Fetching Voters', style: TextStyle(fontSize: 20)),
                          ],
                        ),
                      ),
                    )
                  else if (state.status == AdminStatus.registeredVotersFetched)
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildVoterList(state.voterProfiles, true),
                          _buildVoterList(state.voters, false),
                        ],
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

  Widget _buildVoterList(List voters, bool isVerified) {
    if (voters.isEmpty) {
      return Center(
          child: Text(isVerified ? 'No Verified Voters yet.' : 'No Unverified Voters yet.', style: TextStyle(
            fontSize: Dim.D_25
          ),));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: BouncingScrollPhysics(),
      itemCount: voters.length,
      itemBuilder: (context, index) {
        final voter = voters[index];
        return InkWell(
          onTap: () {},
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(Dim.D_10),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: isVerified
                    ? CachedNetworkImage(
                  imageUrl: (voter as VoterProfile).profileImageUrl,
                  imageBuilder: (context, imageProvider) => Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: imageProvider,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  placeholder: (context, url) => CircularProgressIndicator(),
                  errorWidget: (context, url, error) => Icon(Icons.error),
                )
                    : null,
                title: Text(voter.name, style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 25,
                ),),
                subtitle: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(voter.cnic, style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                      fontSize: 16,
                    ),),
                    Text(voter.email, style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                      fontSize: 16,
                    ),),
                  ],
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'Delete') {
                      final AdminBloc adminBloc = AdminBloc();
                      showDialog(
                        context: context,
                        builder: (_) {
                          return BlocProvider.value(
                            value: adminBloc,
                            child: AlertDialog(
                              title: Text('Confirm Deletion'),
                              content: Text('Are you sure you want to delete this Voter?'),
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
                                    context.read<AdminBloc>().add(DeleteVoterEvent(voterCnic: voter.cnic));
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    return ['Delete'].map((String choice) {
                      return PopupMenuItem<String>(
                        value: choice,
                        child: Text(choice),
                      );
                    }).toList();
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
