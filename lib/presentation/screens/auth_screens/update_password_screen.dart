import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../blocs/auth_bloc/auth_bloc.dart';
import '../../../helper/resources/dimension_resources.dart';
import '../../../helper/resources/string_resources.dart';
import '../../../helper/utils/snack_bar_utils.dart';

class UpdatePasswordScreen extends StatefulWidget {

  String? userEmail;

  UpdatePasswordScreen({super.key, this.userEmail});

  @override
  State<UpdatePasswordScreen> createState() => _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState extends State<UpdatePasswordScreen> {

  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool? isPasswordMatch;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if(state.status == AuthStatus.passwordUpdated){

          oldPasswordController.clear();
          newPasswordController.clear();
          confirmPasswordController.clear();

          CustomSnackBar.show(
            context,
            message: 'Password Updated Successfully',
            backgroundColor: Colors.redAccent,
          );




          Navigator.pop(context);
        }


        if(state.status == AuthStatus.passwordUpdateFailed){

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
            title: Text("Update Password"),
          ),
          body: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(Dim.D_20),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        TextFormField(
                          controller: oldPasswordController,
                          keyboardType: TextInputType.text,
                          decoration: InputDecoration(
                            labelText: 'Old Password',
                            prefixIcon: Icon(
                              Icons.lock,
                              color: Colors.blueAccent,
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
                              return 'Please enter old your password';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: newPasswordController,
                          keyboardType: TextInputType.text,
                          decoration: InputDecoration(
                            labelText: 'New Password',
                            prefixIcon: Icon(
                              Icons.lock,
                              color: Colors.blueAccent,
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
                              return 'Please enter your new password';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: confirmPasswordController,
                          keyboardType: TextInputType.text,
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
                            prefixIcon: Icon(
                              Icons.lock,
                              color: Colors.blueAccent,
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

                        if (state.status == AuthStatus.passwordsDoNotMatch)
                          const Padding(
                            padding: EdgeInsets.only(top: Dim.D_10),
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: Text('Passwords do not match', style: TextStyle(
                                  color: Colors.red
                              ),),
                            ),
                          ),

                        // if (state.status == AuthStatus.passwordUpdateFailed)
                        //   Padding(
                        //     padding: const EdgeInsets.only(top: Dim.D_10),
                        //     child: Align(
                        //       alignment: Alignment.topLeft,
                        //       child: Text(state.errorMessage, style: const TextStyle(
                        //           color: Colors.red
                        //       ),),
                        //     ),
                        //   )



                      ],
                    ),
                  ),
                ),
                Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Dim.D_20,  horizontal: Dim.D_20),
                  child: InkWell(
                    onTap: (){

                      if(formKey.currentState!.validate()){
                        final email = widget.userEmail;
                        final oldPassword = oldPasswordController.text;
                        final newPassword = newPasswordController.text;
                        final confirmNewPassword = confirmPasswordController.text;
                        // Dispatch the UpdatePasswordEvent with old and new passwords
                        context.read<AuthBloc>().add(UpdatePasswordEvent(
                          email: email ?? '',
                          oldPassword: oldPassword,
                          newPassword: newPassword,
                          confirmNewPassword: confirmNewPassword,
                        ));




                      }


                    },
                    child: Container(
                      height: Dim.D_50,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Dim.D_12),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.deepPurple.shade600,
                            Colors.blueAccent,
                          ],
                        ),
                      ),
                      child: state.status == AuthStatus.passwordUpdating
                          ? const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      )
                          : const Center(
                        child: Text(
                          'Continue',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: Dim.D_18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        );
      },
    );
  }
}
