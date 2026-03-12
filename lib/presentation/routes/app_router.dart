import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voting_system/blocs/admin_bloc/admin_bloc.dart';
import 'package:voting_system/blocs/voter_bloc/voter_bloc.dart';
import 'package:voting_system/dataProvider/models/election_model.dart';
import 'package:voting_system/presentation/routes/routes.dart';
import 'package:voting_system/presentation/screens/admin_screens/add_election_screen.dart';
import 'package:voting_system/presentation/screens/admin_screens/add_voter_screen.dart';
import 'package:voting_system/presentation/screens/admin_screens/admin_home_screen.dart';
import 'package:voting_system/presentation/screens/admin_screens/election_details_screen.dart';
import 'package:voting_system/presentation/screens/admin_screens/submitted_elections_screen.dart';
import 'package:voting_system/presentation/screens/auth_screens/read_fingerprint_screen.dart';
import 'package:voting_system/presentation/screens/voter_screens/voter_home_screen.dart';
import 'package:voting_system/presentation/screens/voter_screens/voter_profile_screen.dart';
import 'package:voting_system/presentation/screens/voter_screens/voter_profile_setup_screen.dart';

import '../../blocs/auth_bloc/auth_bloc.dart';
import '../../helper/utils/image_picker_utils.dart';
import '../screens/admin_screens/registered_voters_screen.dart';
import '../screens/admin_screens/upcoming_elections_screen.dart';
import '../screens/auth_screens/admin_registration_screen.dart';
import '../screens/auth_screens/forgot_password_screen.dart';
import '../screens/auth_screens/login_screen.dart';
import '../screens/auth_screens/update_password_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/voter_screens/voter_election_detail_screen.dart';


class AppRouter {
  final ImagePickerUtils imagePickerUtils;

  AppRouter(this.imagePickerUtils);
  Route<dynamic>? generateRoute(RouteSettings routeSettings) {
    String route = routeSettings.name ?? '';


    switch (route) {
      case AppRoutes.ON_SPLASH_SCREEN:
        {
          return MaterialPageRoute(builder: (context) => SplashScreen());
        }
      case AppRoutes.READ_FINGERPRINT_SCREEN:
        {
          return MaterialPageRoute(builder: (context) => ReadFingerPrintScreen());
        }
      case AppRoutes.ON_LOGIN_SCREEN:
        {
          return MaterialPageRoute(
            builder: (context) => BlocProvider(
              create: (context) => AuthBloc(),
              child: LoginScreen(),
            ),
          );
        }

      case AppRoutes.ON_FORGOT_PASSWORD_SCREEN:
        {
          return MaterialPageRoute(
            builder: (context) => BlocProvider(
              create: (context) => AuthBloc(),
              child: ForgotPasswordScreen(),
            ),
          );
        }
      case AppRoutes.ON_UPDATE_PASSWORD_SCREEN:
        var email = routeSettings.arguments as String;
        {
          return MaterialPageRoute(
            builder: (context) => BlocProvider(
              create: (context) => AuthBloc(),
              child: UpdatePasswordScreen(
                userEmail: email,
              ),
            ),
          );
        }

      case AppRoutes.ON_ADMIN_REG_SCREEN:
        {
          return MaterialPageRoute(
            builder: (context) => BlocProvider(
              create: (context) => AuthBloc(),
              child: AdminRegistrationScreen(),
            ),
          );
        }
      case AppRoutes.ON_ADD_VOTER_PROFILE_SCREEN:
        {
          return MaterialPageRoute(
            builder: (context) => BlocProvider(
              create: (context) => AuthBloc(),
              child: AddVoterProfileScreen(),
            ),
          );
        }
      case AppRoutes.ON_ADD_ELECTION_SCREEN:
        {
          return MaterialPageRoute(
            builder: (context) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context)=>AuthBloc()),
                BlocProvider(create: (context)=>AdminBloc()),
              ],
              child: AddElectionScreen(),
            ),
          );
        }

      case AppRoutes.ON_UPCOMING_ELECTION_SCREEN:
        {
          return MaterialPageRoute(
            builder: (context) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context)=>AuthBloc()),
                BlocProvider(create: (context)=>AdminBloc()),
              ],
              child: UpcomingElectionsScreen(),
            ),
          );
        }

      case AppRoutes.ON_ELECTION_DETAILS_SCREEN:

        final election = routeSettings.arguments as ElectionModel;

        {
          return MaterialPageRoute(
            builder: (context) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context)=>AuthBloc()),
                BlocProvider(create: (context)=>AdminBloc()),
              ],
              child: ElectionDetailsScreen(election: election,),
            ),
          );
        }

      case AppRoutes.ON_SUBMITTED_ELECTIONS_SCREEN:


        {
          return MaterialPageRoute(
            builder: (context) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context)=>AuthBloc()),
                BlocProvider(create: (context)=>AdminBloc()),
              ],
              child: SubmittedElectionsScreen(),
            ),
          );
        }

        case AppRoutes.ON_REGISTERED_VOTERS_SCREEN:


        {
          return MaterialPageRoute(
            builder: (context) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context)=>AuthBloc()),
                BlocProvider(create: (context)=>AdminBloc()),
              ],
              child: RegisteredVotersScreen(),
            ),
          );
        }

      case AppRoutes.ON_ADMIN_HOME_SCREEN:
        {
          return MaterialPageRoute(
            builder: (context) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context)=>AuthBloc()),
                BlocProvider(create: (context)=>AdminBloc()),
              ],
              child: AdminHomeScreen(),
            ),
          );
        }

      case AppRoutes.ON_VOTER_PROFILE_SETUP_SCREEN:
        {
          return MaterialPageRoute(
            builder: (context) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context)=>AuthBloc()),
                BlocProvider(create: (context)=>VoterBloc(imagePickerUtils)),
              ],
              child: VoterProfileSetupScreen(),
            ),
          );
        }

      case AppRoutes.ON_VOTER_HOME_SCREEN:
        {
          return MaterialPageRoute(
            builder: (context) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context)=>AuthBloc()),
                BlocProvider(create: (context)=>VoterBloc(imagePickerUtils)),
              ],
              child: VoterHomeScreen(),
            ),
          );
        }
      case AppRoutes.ON_VOTER_PROFILE_SCREEN:
        {
          return MaterialPageRoute(
            builder: (context) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context)=>AuthBloc()),
                BlocProvider(create: (context)=>VoterBloc(imagePickerUtils)),
              ],
              child: VoterProfileScreen(),
            ),
          );
        }

      case AppRoutes.ON_VOTER_ELECTION_DETAILS_SCREEN:

        final election = routeSettings.arguments as ElectionModel;

        {
          return MaterialPageRoute(
            builder: (context) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context)=>AuthBloc()),
                BlocProvider(create: (context)=>VoterBloc(imagePickerUtils)),
              ],
              child: VoterElectionDetailsScreen(election: election,),
            ),
          );
        }

    }

    return null;
  }
}
