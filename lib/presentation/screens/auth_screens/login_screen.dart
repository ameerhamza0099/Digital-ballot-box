import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:local_auth/local_auth.dart';

import '../../../blocs/auth_bloc/auth_bloc.dart';
import '../../../helper/resources/common_keys.dart';
import '../../../helper/resources/dimension_resources.dart';
import '../../../helper/resources/string_resources.dart';
import '../../../helper/utils/snack_bar_utils.dart';
import '../../routes/routes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {


  final LocalAuthentication auth  = LocalAuthentication();


  checkAdminAuth() async {
    bool isAvailable;
    isAvailable = await auth.canCheckBiometrics;
    print('Is Available: $isAvailable');

    if(isAvailable){

      bool result = await auth.authenticate(
          localizedReason: 'Scan your fingerprint to proceed',
          options: AuthenticationOptions(
            biometricOnly: true,
          )
      );
      if(result){

        Navigator.pushNamed(
            context, AppRoutes.ON_ADMIN_REG_SCREEN);

        // Navigator.pushNamed(context, AppRoutes.ON_LOGIN_SCREEN,);
      } else {
        print('Permission denied');

        CustomSnackBar.show(
          context,
          message: 'Permission Denied',
          backgroundColor: Colors.redAccent,
        );

      }

    } else {
      print('No Biometric sensor detected');
    }


  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.center,
          child: SingleChildScrollView(
            child: Container(
              width: 300,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: ListTile(
                      leading: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.white,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child:  Image.asset(
                            "assets/images/voting_icon.png",
                            height: 60,
                          ),
                        ),

                      ),
                      title: const Text(
                        StringResources.STR_AUTH_HEADING_TITLE,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        StringResources.STR_AUTH_HEADING_DESCRIPTION,
                        style: TextStyle(fontWeight: FontWeight.w300),
                      ),
                    ),
                  ),
                  SizedBox(height: Dim.D_50),
                  Container(
                    child: InkWell(
                      onTap: () {
                        _showLoginDialog(STR_VOTER_ROLE);
                      },
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Dim.D_20),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.deepPurple.shade600,
                                Colors.blueAccent,
                              ],
                            )
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: 10,),
                            Container(
                              // width: double.infinity,
                              height: 120,
                              decoration: BoxDecoration(

                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Image.asset(
                                  'assets/images/people.png',
                                  height: 80,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(15),
                              child: Text('VOTER LOGIN', style: TextStyle(
                                color: Colors.white,
                                fontSize: Dim.D_20
                              ),),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Container(
                  //   child: Row(
                  //     mainAxisAlignment: MainAxisAlignment.spaceAround,
                  //     crossAxisAlignment: CrossAxisAlignment.center,
                  //     children: [
                  //       InkWell(
                  //         onTap: () {
                  //           _showLoginDialog(STR_TEACHER_ROLE);
                  //         },
                  //         child: Card(
                  //           child: Column(
                  //             children: [
                  //               Container(
                  //                 width: 120,
                  //                 height: 120,
                  //                 child: Padding(
                  //                   padding: const EdgeInsets.all(8.0),
                  //                   child: Image.asset(
                  //                     'assets/images/teacher.png',
                  //                     height: 80,
                  //                   ),
                  //                 ),
                  //               ),
                  //               Padding(
                  //                 padding: const EdgeInsets.all(8.0),
                  //                 child: Text(StringResources.STR_TEACHER),
                  //               ),
                  //             ],
                  //           ),
                  //         ),
                  //       ),
                  //       SizedBox(width: Dim.D_20),
                  //       InkWell(
                  //         onTap: () {
                  //           _showLoginDialog(STR_STUDENT_ROLE);
                  //         },
                  //         child: Card(
                  //           child: Column(
                  //             children: [
                  //               Container(
                  //                 width: 120,
                  //                 height: 120,
                  //                 child: Padding(
                  //                   padding: const EdgeInsets.all(8.0),
                  //                   child: Image.asset(
                  //                     'assets/images/student.png',
                  //                     height: 80,
                  //                   ),
                  //                 ),
                  //               ),
                  //               const Padding(
                  //                 padding: EdgeInsets.all(8.0),
                  //                 child: Text(StringResources.STR_STUDENT),
                  //               ),
                  //             ],
                  //           ),
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  const SizedBox(height: Dim.D_150),
                  InkWell(
                    onTap: () {
                      _showLoginDialog(STR_ADMIN_ROLE);
                    },
                    onLongPress: () {

                      checkAdminAuth();

                        },
                    child:  Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Dim.D_10),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.deepPurple.shade600,
                              Colors.blueAccent,
                            ],
                          )
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.manage_accounts, color: Colors.white,),
                            SizedBox(width: Dim.D_10),
                            Text(StringResources.STR_ADMIN_LOGIN, style: TextStyle(
                                color: Colors.white,
                                fontSize: Dim.D_20
                            )),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showLoginDialog(String role) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final AuthBloc authBloc = AuthBloc();

    showDialog(
      context: context,
      builder: (context) {
        return BlocProvider.value(
          value: authBloc,
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state.status == AuthStatus.loginSuccess) {
                Navigator.pop(context);

                CustomSnackBar.show(
                  context,
                  message: 'Login Successful as ${state.role}',
                  backgroundColor: Colors.green,
                );


                _navigateToHomeScreen(state.role);

                if(state.role == STR_ADMIN_ROLE){
                  BlocProvider.of<AuthBloc>(context).add(LoadAdminDataEvent());
                }

              }

            },
            builder: (context, state) {
              final loginRole = role == 'voter' ? 'Voter' : 'Admin';

              final LocalAuthentication auth  = LocalAuthentication();


              checkAuth() async {
                bool isAvailable;
                isAvailable = await auth.canCheckBiometrics;
                print('Is Available: $isAvailable');

                if(isAvailable){

                  bool result = await auth.authenticate(
                      localizedReason: 'Scan your fingerprint to proceed',
                      options: AuthenticationOptions(
                        biometricOnly: true,
                      )
                  );
                  if(result){
                    authBloc.add(LoginEvent(
                      email: emailController.text,
                      password: passwordController.text,
                      role: role,
                    ));

                    // Navigator.pushNamed(context, AppRoutes.ON_LOGIN_SCREEN,);
                  } else {
                    print('Permission denied');

                    CustomSnackBar.show(
                      context,
                      message: 'Permission Denied',
                      backgroundColor: Colors.redAccent,
                    );

                  }

                } else {
                  print('No Biometric sensor detected');
                }





              }

              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Dim.D_10)
                ),

                title: Center(child: Text('Login as $loginRole', style: TextStyle(
                  fontSize: Dim.D_20,
                  fontWeight: FontWeight.w300

                ),)),
                content: Flexible(
                  child: SizedBox(
                    width: Dim.D_480,
                    // height: Dim.D_230,
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextFormField(
                            onChanged: (value) {
                              BlocProvider.of<AuthBloc>(context)
                                  .add(EmailFieldTextChangedEvent(value));
                            },
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(
                                  Icons.email,
                                )),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email';
                              }
                              return null;
                            },
                          ),
                          if (state.status == AuthStatus.inValidEmail)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                state.emailInvalidText,
                                style: const TextStyle(
                                    color: Colors.redAccent, fontSize: Dim.D_12),
                              ),
                            ),
                          SizedBox(height: 15),
                          TextFormField(
                            controller: passwordController,
                            keyboardType: TextInputType.text,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: Icon(
                                Icons.lock,
                              ),
                              suffixIcon: GestureDetector(
                                  onTap: () {
                                    context
                                        .read<AuthBloc>()
                                        .add(TogglePasswordVisibilityEvent());
                                  },
                                  child: (state.passwordVisibility ==
                                          PasswordVisibility.hidden)
                                      ? const Icon(
                                          Icons.visibility,
                                          color: Colors.grey,
                                        )
                                      : const Icon(
                                          Icons.visibility_off,
                                          color: Colors.grey,
                                        )),
                            ),
                            obscureText: state.passwordVisibility ==
                                PasswordVisibility.hidden,
                            obscuringCharacter:
                                StringResources.STR_PASSWORD_OBSCURING_TEXT,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              return null;
                            },
                          ),
                  
                          if (state.status == AuthStatus.failed)
                            Padding(
                              padding: const EdgeInsets.only(top: Dim.D_10),
                              child: Align(
                                alignment: Alignment.topLeft,
                                child: Text(state.errorMessage, style: const TextStyle(
                                  color: Colors.red
                                ),),
                              ),
                            )
                  
                  
                  
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {

                      Navigator.pushNamed(context, AppRoutes.ON_FORGOT_PASSWORD_SCREEN);
                    },
                    child: Text("Forgot Password?"),
                  ),
                  InkWell(
                    onTap: () {


                      if (formKey.currentState!.validate()) {

                        checkAuth();

                        // authBloc.add(LoginEvent(
                        //   email: emailController.text,
                        //   password: passwordController.text,
                        //   role: role,
                        // ));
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
                        child: (state.status == AuthStatus.loadingLogin)
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Login',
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
              );
            },
          ),
        );
      },
    );
  }

  void _navigateToHomeScreen(String role) {
     if (role == STR_VOTER_ROLE) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.ON_VOTER_PROFILE_SETUP_SCREEN, (route) => false);
      // Navigator.pushAndRemoveUntil(
      //     context,
      //     MaterialPageRoute(builder: (context) => StudentHomeScreen()),
      //     (Route<dynamic> route) => false);
    } else if (role == STR_ADMIN_ROLE) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.ON_ADMIN_HOME_SCREEN, (route) => false);
      // Navigator.pushAndRemoveUntil(
      //     context,
      //     MaterialPageRoute(builder: (context) => AdminHomeScreen()),
      //     (Route<dynamic> route) => false);
    }
  }
}
