import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voting_system/blocs/admin_bloc/admin_bloc.dart';
import 'package:voting_system/blocs/admin_bloc/admin_bloc.dart';
import 'package:voting_system/presentation/widgets/user_card.dart';

import '../../routes/routes.dart';
import '../../widgets/election_card.dart';

class AdminUserManagementScreen extends StatefulWidget {
  const AdminUserManagementScreen({super.key});

  @override
  State<AdminUserManagementScreen> createState() =>
      _AdminUserManagementScreenState();
}

class _AdminUserManagementScreenState extends State<AdminUserManagementScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(
            color: Colors.white
        ),
        title: Text('Registered Users'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ListView.builder(
                  itemCount: 10,
                  itemBuilder: (context, index){
                    return UserCard();

                  }),
            )
          ],
        ),
      ),
      // floatingActionButton: FloatingActionButton(
      //   backgroundColor: Colors.deepPurple.shade600,
      //   child: Icon(Icons.person, color: Colors.white,),
      //   onPressed: () {
      //     Navigator.pushNamed(context, AppRoutes.ON_ADD_VOTER_PROFILE_SCREEN);
      //   },
      //
      // ),
    );
  }
}
