import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../blocs/auth_bloc/auth_bloc.dart';
import '../../../helper/resources/dimension_resources.dart';
import '../../../helper/utils/snack_bar_utils.dart';
import '../../routes/routes.dart';

class ForgotPasswordScreen extends StatefulWidget {
  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController _emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.passwordResetInstructionsSent) {

          CustomSnackBar.show(
            context,
            message: 'Password reset link has been sent to ${_emailController.text}',
            backgroundColor: Colors.green,
          );


          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.ON_LOGIN_SCREEN, (route) => false);


        }

        if (state.status == AuthStatus.failed) {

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
            title: Text('Forgot Password'),
          ),
          body: Align(
            alignment: Alignment.center,
            child: Container(
              width: 300,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(height: Dim.D_30),
                  ListTile(
                    leading: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.white,
                      ),
                      child: Image.asset("assets/images/oep_icon_2.png", height: screenWidth * 0.2),
                    ),
                    title: Text("Forgot Password?", style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("Enter your email to continue.", style: TextStyle(fontWeight: FontWeight.w300)),
                  ),
                  SizedBox(height: Dim.D_20),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            onChanged: (value) {
                              BlocProvider.of<AuthBloc>(context)
                                  .add(EmailFieldTextChangedEvent(value));
                            },
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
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
                          SizedBox(height: 20),

                          InkWell(
                            onTap: () {
                              if (_formKey.currentState!.validate()) {
                                BlocProvider.of<AuthBloc>(context).add(ResetPasswordEvent(_emailController.text));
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
                                child: (state.status == AuthStatus.resettingPassword)
                                    ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                                    : const Text(
                                  'Submit',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: Dim.D_20,
                                  ),
                                ),
                              ),
                            ),
                          ),


                        ],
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