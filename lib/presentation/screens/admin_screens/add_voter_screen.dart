import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../blocs/auth_bloc/auth_bloc.dart';
import '../../../dataProvider/models/voter_model.dart';
import '../../../helper/resources/dimension_resources.dart';
import '../../../helper/resources/string_resources.dart';
import '../../../helper/utils/snack_bar_utils.dart';
import '../../routes/routes.dart';


class AddVoterProfileScreen extends StatefulWidget {
  const AddVoterProfileScreen({super.key});

  @override
  _AddVoterProfileScreenState createState() => _AddVoterProfileScreenState();
}

class _AddVoterProfileScreenState extends State<AddVoterProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  TextEditingController _emailController = TextEditingController();
  TextEditingController _passwordController = TextEditingController();
  TextEditingController _nameController = TextEditingController();
  TextEditingController _cnicController = TextEditingController();


  late String _userId;

  @override
  void initState() {
    super.initState();
    // Generate userId when the screen initializes
    _userId = Uuid().v4();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.voterRegistered) {

          CustomSnackBar.show(
            context,
            message: StringResources.STR_VOTER_REGISTERED_SUCCESSFULLY,
            backgroundColor: Colors.green,
          );

          Navigator.pop(context);

          // Navigator.pushNamedAndRemoveUntil(context, AppRoutes.ON_ADMIN_HOME_SCREEN, (route) => false);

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
            iconTheme: IconThemeData(
              color: Colors.white
            ),
            title: Text('Voter Profile'),
          ),
          body: Padding(
            padding: EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Dim.D_20),
                      child: Column(
                        children: [
                          buildTextField(
                            controller: _nameController,
                            hintText: 'User Name',
                            prefixIcon: Icons.person,

                          ),
                          SizedBox(height: 10),
                          buildTextField(
                            onChangeFunction: (value) {
                              BlocProvider.of<AuthBloc>(context)
                                  .add(EmailFieldTextChangedEvent(value));
                            },
                            controller: _emailController,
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
                          SizedBox(height: 10),
                          buildTextField(
                            controller: _passwordController,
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
                            controller: _cnicController,
                            hintText: 'CNIC',
                            prefixIcon: Icons.credit_card,
                            textInputType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChangeFunction: (value) {
                              BlocProvider.of<AuthBloc>(context)
                                  .add(CnicFieldTextChangedEvent(value));
                            },
                          ),
                          if (state.status == AuthStatus.inValidCnic)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                state.cnicInvalidText,
                                style: const TextStyle(
                                    color: Colors.redAccent, fontSize: Dim.D_12),
                              ),
                            ),


                        ],
                      ),
                    ),

                    SizedBox(height: 20.0),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: Dim.D_50,  horizontal: Dim.D_20),
                      child: InkWell(
                        onTap: () {
                          if (state.status == AuthStatus.voterRegistering) {
                            CustomSnackBar.show(
                              context,
                              message: 'Processing... Please Wait',
                              backgroundColor: Colors.redAccent,
                            );


                            return;
                          } else if (state.isValidCnic == false
                              || state.isValidEmail == false
                              || state.isValidPassword == false) {
                            CustomSnackBar.show(
                              context,
                              message: 'Please recheck fields',
                              backgroundColor: Colors.redAccent,
                            );


                            return;
                          }else if(state.status != AuthStatus.voterRegistering
                          && state.isValidCnic == true
                          && state.isValidEmail == true
                          && state.isValidPassword == true
                          ){
                            _registerUser();
                          }

                        },
                        child: Container(
                          height: Dim.D_50,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Dim.D_12),
                            color: (state.isValidCnic == true
                                && state.isValidEmail == true
                                && state.isValidPassword == true) ? Colors.deepPurple.shade600 : Colors.grey,
                          ),
                          child: state.status == AuthStatus.voterRegistering
                              ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                              : const Center(
                            child: Text(
                              'Register User',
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
    TextInputType? textInputType,
    final String? obscuringCharacter,
    void Function()? suffixIconFunction,
    ValueChanged<String>? onChangeFunction,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      onChanged: onChangeFunction,
      controller: controller,
      keyboardType: textInputType ?? TextInputType.text,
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




  void _registerUser() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();
      final cnic = _cnicController.text.trim();
        BlocProvider.of<AuthBloc>(context).add(RegisterVoterEvent(
          name: name,
          email: email,
          password: password,
          cnic: cnic,
          userId: _userId,
        ));

    }
  }



  String generateUserId() {

    final Uuid uuid = Uuid();

    // You can use the uuid package to generate a UUID
    // For simplicity, let's just return a random number here
    return uuid.v1.toString();
  }
}