import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../blocs/auth_bloc/auth_bloc.dart';
import '../../../helper/resources/dimension_resources.dart';
import '../../../helper/resources/string_resources.dart';
import '../../../helper/utils/snack_bar_utils.dart';
import '../../routes/routes.dart';

class AdminRegistrationScreen extends StatefulWidget {
  const AdminRegistrationScreen({Key? key}) : super(key: key);

  @override
  State<AdminRegistrationScreen> createState() =>
      _AdminRegistrationScreenState();
}

class _AdminRegistrationScreenState extends State<AdminRegistrationScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController positionController = TextEditingController();
  final TextEditingController designationController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    positionController.dispose();
    departmentController.dispose();
    designationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {

        if(state.status == AuthStatus.adminRegistered){

          CustomSnackBar.show(
            context,
            message: StringResources.STR_ADMIN_REGISTERED_SUCCESSFULLY,
            backgroundColor: Colors.green,
          );


          Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.ON_LOGIN_SCREEN,
                  (route) => false);

        }

        if(state.status == AuthStatus.failed){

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
            title: const Text('Admin Registration'),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: Dim.D_20, vertical: Dim.D_20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Enter Admin Details",
                        style: TextStyle(fontSize: Dim.D_20),
                      ),
                    ),
                    const SizedBox(height: Dim.D_10),
                    buildTextField(
                      onChangeFunction: (value) {
                        BlocProvider.of<AuthBloc>(context)
                            .add(EmailFieldTextChangedEvent(value));
                      },
                      controller: emailController,
                      hintText: 'Email',
                      prefixIcon: Icons.email,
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
                    buildTextField(
                      controller: passwordController,
                      hintText: 'Password',
                      prefixIcon: Icons.lock,
                      obscureText: state.passwordVisibility == PasswordVisibility.hidden,
                      obscuringCharacter: StringResources.STR_PASSWORD_OBSCURING_TEXT,
                      suffixIcon: GestureDetector(
                        onTap: (){
                          context.read<AuthBloc>().add(TogglePasswordVisibilityEvent());
                        },
                          child: (state.passwordVisibility == PasswordVisibility.hidden) ?
                          const Icon(Icons.visibility,color: Colors.grey,) :
                          const Icon(Icons.visibility_off,color: Colors.grey,)
                      ),
                      onChangeFunction: (value) {
                        BlocProvider.of<AuthBloc>(context)
                            .add(PasswordFieldTextChangedEvent(value));
                      },
                       ),
                    if (state.status == AuthStatus.inValidPassword)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          state.passwordInvalidText,
                          style: const TextStyle(
                              color: Colors.redAccent, fontSize: Dim.D_12),
                        ),
                      ),
                    buildTextField(
                      controller: nameController,
                      hintText: 'User Name',
                      prefixIcon: Icons.person,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                      ],
                    ),
                    buildTextField(
                      controller: positionController,
                      hintText: 'Position',
                      prefixIcon: Icons.work,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                      ],
                    ),
                    buildTextField(
                      controller: designationController,
                      hintText: 'Designation',
                      prefixIcon: Icons.history_edu_rounded,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                      ],
                    ),
                    buildTextField(
                      controller: departmentController,
                      hintText: 'Department',
                      prefixIcon: CupertinoIcons.building_2_fill,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: Dim.D_20),
                      child: InkWell(
                        onTap: (){
                          if (_formKey.currentState!.validate()) {
                            context.read<AuthBloc>().add(RegisterAdminEvent(
                                email: emailController.text,
                                password: passwordController.text,
                                name: nameController.text,
                                position: positionController.text,
                                designation: designationController.text,
                                department: departmentController.text
                            )
                            );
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
                          child: state.status == AuthStatus.adminRegistering
                              ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                              : const Center(
                            child: Text(
                              'SUBMIT',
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
            ),
          ),
        );
      },
    );
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
    bool? obscureText,
    final String? obscuringCharacter,
    void Function()? suffixIconFunction,
    ValueChanged<String>? onChangeFunction,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      onChanged: onChangeFunction,
      controller: controller,
      decoration: InputDecoration(
        labelText: hintText,
        prefixIcon: Icon(
          prefixIcon,
        ),
        suffixIcon: suffixIcon,
      ),
      obscureText: obscureText ?? false,
      inputFormatters: inputFormatters,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter $hintText';
        }
        return null;
      },
    );
  }


// Widget buildTextField({
  //   required TextEditingController controller,
  //   required String hintText,
  //   required IconData prefixIcon,
  //   Widget? suffixIcon,
  //    bool? obscureText,
  //   final String? obscuringCharacter,
  //   void Function()? suffixIconFunction,
  //   ValueChanged<String>? onChangeFunction,
  // }) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: Dim.D_10),
  //     child: TextFormField(
  //       onChanged: onChangeFunction,
  //       controller: controller,
  //       decoration: InputDecoration(
  //         labelText: hintText,
  //         prefixIcon: Icon(
  //           prefixIcon,
  //         ),
  //         suffixIcon: suffixIcon,
  //       ),
  //       obscureText: obscureText ?? false,
  //       validator: (value) {
  //         if (value == null || value.isEmpty) {
  //           return 'Please enter $hintText';
  //         }
  //         return null;
  //       },
  //     ),
  //   );
  // }
}
