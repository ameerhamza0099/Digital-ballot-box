import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voting_system/helper/extensions/extension_functions.dart';


import '../../helper/resources/common_keys.dart';
import '../../helper/resources/string_resources.dart';


part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthState()) {


    on<EmailFieldTextChangedEvent>(emailTextChangedEvent);
    on<PasswordFieldTextChangedEvent>(passwordFieldTextChangedEvent);
    on<CnicFieldTextChangedEvent>(cnicFieldTextChangedEvent);

    on<TogglePasswordVisibilityEvent>(togglePasswordVisibilityEvent);

    on<RegisterAdminEvent>(registerAdminEvent);
    on<RegisterTeacherEvent>(registerTeacherEvent);
    on<RegisterVoterEvent>(registerVoterEvent);

    on<LoginEvent>(loginEvent);
    //
    // on<LoadAdminDataEvent>(loadAdminDataEvent);
    // on<LoadTeacherDataEvent>(loadTeacherDataEvent);
    // on<LoadStudentDataEvent>(loadStudentDataEvent);

    on<LogoutEvent>(logoutEvent);

    on<ResetPasswordEvent>(resetPasswordEvent);
    on<UpdatePasswordEvent>(_updatePasswordEvent);




  }

  void emailTextChangedEvent(
      EmailFieldTextChangedEvent event, Emitter<AuthState> emit) {

    print("Email Value: ${event.emailValue}");
    final emailValidationResult = event.emailValue.validateEmail();
    if (emailValidationResult != null) {
      emit(state.copyWith(
          status: AuthStatus.inValidEmail,
          emailInvalidText: emailValidationResult,
          isValidEmail: false));
    } else {
      emit(state.copyWith(status: AuthStatus.validEmail, isValidEmail: true));
    }
  }


  void passwordFieldTextChangedEvent(
      PasswordFieldTextChangedEvent event, Emitter<AuthState> emit) {
    final passwordValidationResult = event.passwordValue.validatePassword();
    if (passwordValidationResult != null) {
      emit(state.copyWith(
          status: AuthStatus.inValidPassword,
          passwordInvalidText: passwordValidationResult,
          isValidPassword: false));
    } else {
      emit(state.copyWith(status: AuthStatus.validPassword, isValidPassword: true));
    }
  }

  void cnicFieldTextChangedEvent(
      CnicFieldTextChangedEvent event, Emitter<AuthState> emit) {
    final cnicValidationResult = event.cnicValue.validateCnic();
    if (cnicValidationResult != null) {
      emit(state.copyWith(
          status: AuthStatus.inValidCnic,
          cnicInvalidText: cnicValidationResult,
          isValidCnic: false));
    } else {
      emit(state.copyWith(status: AuthStatus.validCnic, isValidCnic: true));
    }
  }

  void togglePasswordVisibilityEvent(
      TogglePasswordVisibilityEvent event, Emitter<AuthState> emit) {
    final visibility = state.passwordVisibility == PasswordVisibility.visible
        ? PasswordVisibility.hidden
        : PasswordVisibility.visible;

    emit(state.copyWith(passwordVisibility: visibility));
  }


  FutureOr<void> registerAdminEvent(
      RegisterAdminEvent event, Emitter<AuthState> emit) async {
    try {
      // Start by showing loading status
      emit(state.copyWith(status: AuthStatus.adminRegistering));

      // Create admin user in Firebase Authentication
      final UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
          email: event.email, password: event.password);
      final User? user = userCredential.user;

      print("USER IN FIREBASE: ${user.toString()}");

      if (user != null) {
        // User created successfully, now save admin details in Firestore
        final String userId = user.uid;
        print("REGISTERED USER ID IN FIREBASE: ${userId.toString()}");
        final CollectionReference adminCollection =
        FirebaseFirestore.instance.collection(STR_ADMIN_COLLECTION_KEY);
        await adminCollection.doc(userId).set({
          STR_EMAIL: event.email,
          STR_NAME: event.name,
          STR_POSITION: event.position,
          STR_DESIGNATION: event.designation,
          STR_DEPARTMENT: event.department,
          STR_ROLE: STR_ADMIN_ROLE,
        });

        // Emit success state
        emit(state.copyWith(status: AuthStatus.adminRegistered));
      } else {
        // Failed to create user
        emit(state.copyWith(
            status: AuthStatus.failed,
            errorMessage: StringResources.STR_FAILED_TO_CREATE_ADMIN));
      }
    } catch (e) {
      // Error occurred during registration
      emit(state.copyWith(
          status: AuthStatus.failed, errorMessage: e.toString()));
    }
  }


  FutureOr<void> registerTeacherEvent(
      RegisterTeacherEvent event, Emitter<AuthState> emit) async {
    try {
      // Start by showing loading status
      emit(state.copyWith(status: AuthStatus.teacherRegistering));

      // Check if the employeeId already exists in the Firestore teacher collection
      final QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection(STR_TEACHER_ROLE)
          .where(STR_EMPLOYEE_ID, isEqualTo: event.employeeId)
          .get();

      // If the querySnapshot has any documents, it means the employeeId already exists
      if (querySnapshot.docs.isNotEmpty) {
        emit(state.copyWith(
            status: AuthStatus.failed,
            errorMessage: 'Employee ID already exists. Please choose another.'));
        return;
      }

      // Create teacher user in Firebase Authentication
      final UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
          email: event.email, password: event.password);
      final User? user = userCredential.user;

      if (user != null) {
        // User created successfully, now save teacher details in Firestore
        final String userId = user.uid;
        final CollectionReference teacherCollection =
        FirebaseFirestore.instance.collection(STR_TEACHER_ROLE);
        await teacherCollection.doc(userId).set({
          STR_EMAIL: event.email,
          STR_NAME: event.name,
          STR_COURSE: event.course,
          STR_DESIGNATION: event.designation,
          STR_EMPLOYEE_ID: event.employeeId,
          STR_ROLE: STR_TEACHER_ROLE,
        });

        // Emit success state
        emit(state.copyWith(status: AuthStatus.teacherRegistered));
      } else {
        // Failed to create user
        emit(state.copyWith(
            status: AuthStatus.failed,
            errorMessage: 'Failed to create user. Please try again.'));
      }
    } catch (e) {
      // Error occurred during registration
      emit(state.copyWith(
          status: AuthStatus.failed, errorMessage: e.toString()));
    }
  }

  FutureOr<void> registerVoterEvent(
      RegisterVoterEvent event, Emitter<AuthState> emit) async {
    try {
      // Start by showing loading status
      emit(state.copyWith(status: AuthStatus.voterRegistering));

      // Check if the employeeId already exists in the Firestore teacher collection
      final QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('voter')
          .where('cnic', isEqualTo: event.cnic)
          .get();

      // If the querySnapshot has any documents, it means the employeeId already exists
      if (querySnapshot.docs.isNotEmpty) {
        emit(state.copyWith(
            status: AuthStatus.failed,
            errorMessage: 'CNIC already exists. Please choose another.'));
        return;
      }

      // Create teacher user in Firebase Authentication
      final UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
          email: event.email, password: event.password);
      final User? user = userCredential.user;

      if (user != null) {
        // User created successfully, now save teacher details in Firestore
        final String userId = user.uid;
        final CollectionReference voterCollection =
        FirebaseFirestore.instance.collection('voter');
        await voterCollection.doc(userId).set({
          STR_EMAIL: event.email,
          STR_NAME: event.name,
          STR_ROLE: STR_VOTER_ROLE,
          'cnic': event.cnic,

        });

        // Emit success state
        emit(state.copyWith(status: AuthStatus.voterRegistered));
      } else {
        // Failed to create user
        emit(state.copyWith(
            status: AuthStatus.failed,
            errorMessage: 'Failed to create user. Please try again.'));
      }
    } catch (e) {
      // Error occurred during registration
      emit(state.copyWith(
          status: AuthStatus.failed, errorMessage: e.toString()));
    }
  }

  // FutureOr<void> registerTeacherEvent(
  //     RegisterTeacherEvent event, Emitter<AuthState> emit) async {
  //   try {
  //     // Start by showing loading status
  //     emit(state.copyWith(status: AuthStatus.teacherRegistering));
  //
  //     // Create teacher user in Firebase Authentication
  //     final UserCredential userCredential = await FirebaseAuth.instance
  //         .createUserWithEmailAndPassword(
  //         email: event.email, password: event.password);
  //     final User? user = userCredential.user;
  //
  //     print("USER IN FIREBASE: ${user.toString()}");
  //
  //     if (user != null) {
  //       // User created successfully, now save teacher details in Firestore
  //       final String userId = user.uid;
  //       print("REGISTERED USER ID IN FIREBASE: ${userId.toString()}");
  //       final CollectionReference teacherCollection =
  //       FirebaseFirestore.instance.collection(STR_TEACHER_ROLE);
  //       await teacherCollection.doc(userId).set({
  //         STR_EMAIL: event.email,
  //         STR_NAME: event.name,
  //         STR_COURSE: event.course,
  //         STR_DESIGNATION: event.designation,
  //         STR_EMPLOYEE_ID: event.employeeId,
  //         STR_ROLE: STR_TEACHER_ROLE,
  //       });
  //
  //       // Emit success state
  //       emit(state.copyWith(status: AuthStatus.teacherRegistered));
  //     } else {
  //       // Failed to create user
  //       emit(state.copyWith(
  //           status: AuthStatus.failed,
  //           errorMessage: StringResources.STR_FAILED_TO_CREATE_TEACHER));
  //     }
  //   } catch (e) {
  //     // Error occurred during registration
  //     emit(state.copyWith(
  //         status: AuthStatus.failed, errorMessage: e.toString()));
  //   }
  // }


  // FutureOr<void> registerStudentEvent(
  //     RegisterStudentEvent event, Emitter<AuthState> emit) async {
  //   try {
  //     // Start by showing loading status
  //     emit(state.copyWith(status: AuthStatus.studentRegistering));
  //
  //     // Check if the rollNumber already exists in the Firestore student collection
  //     final QuerySnapshot querySnapshot = await FirebaseFirestore.instance
  //         .collection(STR_STUDENT_ROLE)
  //         .where(STR_ROLL_NUMBER, isEqualTo: event.rollNumber)
  //         .get();
  //
  //     // If the querySnapshot has any documents, it means the rollNumber already exists
  //     if (querySnapshot.docs.isNotEmpty) {
  //       emit(state.copyWith(
  //           status: AuthStatus.failed,
  //           errorMessage: 'Roll number already exists. Please choose another.'));
  //       return;
  //     }
  //
  //     // Create student user in Firebase Authentication
  //     final UserCredential userCredential = await FirebaseAuth.instance
  //         .createUserWithEmailAndPassword(
  //         email: event.email, password: event.password);
  //     final User? user = userCredential.user;
  //
  //     if (user != null) {
  //       // User created successfully, now save student details in Firestore
  //       final String userId = user.uid;
  //       final CollectionReference studentCollection =
  //       FirebaseFirestore.instance.collection(STR_STUDENT_ROLE);
  //       await studentCollection.doc(userId).set({
  //         STR_EMAIL: event.email,
  //         STR_NAME: event.name,
  //         STR_ROLL_NUMBER: event.rollNumber,
  //         STR_SEMESTER: event.semester,
  //         STR_DEPARTMENT: event.department,
  //         STR_ROLE: STR_STUDENT_ROLE,
  //       });
  //
  //       // Emit success state
  //       emit(state.copyWith(status: AuthStatus.studentRegistered));
  //     } else {
  //       // Failed to create user
  //       emit(state.copyWith(
  //           status: AuthStatus.failed,
  //           errorMessage: 'Failed to create user. Please try again.'));
  //     }
  //   } catch (e) {
  //     // Error occurred during registration
  //     emit(state.copyWith(
  //         status: AuthStatus.failed, errorMessage: e.toString()));
  //   }
  // }



  // FutureOr<void> registerStudentEvent(
  //     RegisterStudentEvent event, Emitter<AuthState> emit) async {
  //   try {
  //     // Start by showing loading status
  //     emit(state.copyWith(status: AuthStatus.studentRegistering));
  //
  //     // Create student user in Firebase Authentication
  //     final UserCredential userCredential = await FirebaseAuth.instance
  //         .createUserWithEmailAndPassword(
  //         email: event.email, password: event.password);
  //     final User? user = userCredential.user;
  //
  //     print("USER IN FIREBASE: ${user.toString()}");
  //
  //     if (user != null) {
  //       // User created successfully, now save student details in Firestore
  //       final String userId = user.uid;
  //       print("REGISTERED USER ID IN FIREBASE: ${userId.toString()}");
  //       final CollectionReference studentCollection =
  //       FirebaseFirestore.instance.collection(STR_STUDENT_ROLE);
  //       await studentCollection.doc(userId).set({
  //         STR_EMAIL: event.email,
  //         STR_NAME: event.name,
  //         STR_ROLL_NUMBER: event.rollNumber,
  //         STR_SEMESTER: event.semester,
  //         STR_DEPARTMENT: event.department,
  //         STR_ROLE: STR_STUDENT_ROLE,
  //       });
  //
  //       // Emit success state
  //       emit(state.copyWith(status: AuthStatus.studentRegistered));
  //     } else {
  //       // Failed to create user
  //       emit(state.copyWith(
  //           status: AuthStatus.failed,
  //           errorMessage: StringResources.STR_FAILED_TO_CREATE_STUDENT));
  //     }
  //   } catch (e) {
  //     // Error occurred during registration
  //     emit(state.copyWith(
  //         status: AuthStatus.failed, errorMessage: e.toString()));
  //   }
  // }

  FutureOr<void> loginEvent(LoginEvent event, Emitter<AuthState> emit) async {
    try {
      // Start by showing loading status
      emit(state.copyWith(status: AuthStatus.loadingLogin));

      // Authenticate user with Firebase Authentication
      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
          email: event.email, password: event.password);

      final User? user = userCredential.user;

      if (user != null) {
        // User authenticated successfully, now fetch user role from Firestore
        final String userId = user.uid;

        final DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection(event.role)
            .doc(userId)
            .get();

        if (userDoc.exists) {
          // User document found in Firestore, retrieve role
          final String userRole = userDoc.get(STR_ROLE);

          if (userRole == event.role) {

            await saveUserDataInPreferences(userId, userRole);


            // User role matches the requested role, emit success status
            emit(state.copyWith(
              status: AuthStatus.loginSuccess,
              role: userRole,
            ));

          } else {
            // User role does not match the requested role, emit failure status
            emit(state.copyWith(
              status: AuthStatus.failed,
              errorMessage: StringResources.STR_ROLE_MISMATCH,
            ));
          }
        } else {
          // User document not found in Firestore, emit failure status
          emit(state.copyWith(
            status: AuthStatus.failed,
            errorMessage: StringResources.STR_ACCESS_DENIED,
          ));
        }
      } else {
        // Failed to authenticate user, emit failure status
        emit(state.copyWith(
          status: AuthStatus.failed,
          errorMessage: StringResources.STR_AUTH_FAILED,
        ));
      }
    } catch (e) {
      // Error occurred during login process, emit failure status
      emit(state.copyWith(
        status: AuthStatus.failed,
        errorMessage: e.toString(),
      ));
    }
  }

  // FutureOr<void> loadAdminDataEvent(LoadAdminDataEvent event, Emitter<AuthState> emit) async {
  //
  //   print('FETCHING ADMIN DATA');
  //
  //   emit(state.copyWith(status: AuthStatus.loadingAdminData));
  //
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   final  userId = prefs.getString(STR_USER_ID);
  //   // Fetch admin data from Firestore based on userId
  //   final DocumentSnapshot adminDoc = await FirebaseFirestore.instance
  //       .collection(STR_ADMIN_COLLECTION_KEY)
  //       .doc(userId)
  //       .get();
  //
  //   if (adminDoc.exists) {
  //     // Admin document found, parse data and emit success status
  //     final AdminModel adminData = AdminModel.fromJson(adminDoc.data() as Map<String, dynamic>);
  //     emit(state.copyWith(adminData: adminData, status: AuthStatus.adminDataLoaded));
  //   } else {
  //     // Admin document not found, emit failure status
  //     emit(state.copyWith(
  //       status: AuthStatus.failed,
  //       errorMessage: 'Admin data not found',
  //     ));
  //   }
  //
  //   try {
  //
  //   } catch (e) {
  //     // Error occurred during data fetching, emit failure status
  //     emit(state.copyWith(
  //       status: AuthStatus.failed,
  //       errorMessage: e.toString(),
  //     ));
  //   }
  // }
  //
  //
  // FutureOr<void> loadTeacherDataEvent(LoadTeacherDataEvent event, Emitter<AuthState> emit) async {
  //
  //   print('FETCHING TEACHER DATA');
  //
  //   emit(state.copyWith(status: AuthStatus.loadingAdminData));
  //
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   final  userId = prefs.getString(STR_USER_ID);
  //   // Fetch admin data from Firestore based on userId
  //   final DocumentSnapshot teacherDoc = await FirebaseFirestore.instance
  //       .collection(STR_TEACHER_COLLECTION_KEY)
  //       .doc(userId)
  //       .get();
  //
  //   if (teacherDoc.exists) {
  //     // Admin document found, parse data and emit success status
  //     final TeacherModel teacherData = TeacherModel.fromJson(teacherDoc.data() as Map<String, dynamic>);
  //     emit(state.copyWith(teacherData: teacherData, status: AuthStatus.teacherDataLoaded));
  //   } else {
  //     // Admin document not found, emit failure status
  //     emit(state.copyWith(
  //       status: AuthStatus.failed,
  //       errorMessage: 'Teacher data not found',
  //     ));
  //   }
  //
  //   try {
  //
  //   } catch (e) {
  //     // Error occurred during data fetching, emit failure status
  //     emit(state.copyWith(
  //       status: AuthStatus.failed,
  //       errorMessage: e.toString(),
  //     ));
  //   }
  // }
  //
  //
  // FutureOr<void> loadStudentDataEvent(LoadStudentDataEvent event, Emitter<AuthState> emit) async {
  //
  //   print('FETCHING STUDENT DATA');
  //
  //   emit(state.copyWith(status: AuthStatus.loadingAdminData));
  //
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   final  userId = prefs.getString(STR_USER_ID);
  //   // Fetch admin data from Firestore based on userId
  //   final DocumentSnapshot studentDoc = await FirebaseFirestore.instance
  //       .collection(STR_STUDENT_COLLECTION_KEY)
  //       .doc(userId)
  //       .get();
  //
  //   if (studentDoc.exists) {
  //     // Admin document found, parse data and emit success status
  //     final StudentModel studentData = StudentModel.fromJson(studentDoc.data() as Map<String, dynamic>);
  //     emit(state.copyWith(studentData: studentData, status: AuthStatus.studentDataLoaded));
  //   } else {
  //     // Admin document not found, emit failure status
  //     emit(state.copyWith(
  //       status: AuthStatus.failed,
  //       errorMessage: 'Student data not found',
  //     ));
  //   }
  //
  //   try {
  //
  //   } catch (e) {
  //     // Error occurred during data fetching, emit failure status
  //     emit(state.copyWith(
  //       status: AuthStatus.failed,
  //       errorMessage: e.toString(),
  //     ));
  //   }
  // }


  FutureOr<void> logoutEvent(LogoutEvent event, Emitter<AuthState> emit) async {
    try {
      // Sign out user from Firebase Authentication
      await FirebaseAuth.instance.signOut();

      // Clear shared preferences
      clearUserData();

      // Emit success status
      emit(state.copyWith(
        status: AuthStatus.loggedOut,
        role: 'default', // Set role to default user
      ));
    } catch (e) {
      // Error occurred during logout process, emit failure status
      emit(state.copyWith(
        status: AuthStatus.failed,
        errorMessage: e.toString(),
      ));
    }
  }


  // Bloc
  FutureOr<void> resetPasswordEvent(ResetPasswordEvent event, Emitter<AuthState> emit) async {
    try {
      emit(state.copyWith(status: AuthStatus.resettingPassword));

      final auth = FirebaseAuth.instance;

      await auth.sendPasswordResetEmail(email: event.userEmail);
      emit(state.copyWith(status: AuthStatus.passwordResetInstructionsSent));
    } catch (e) {
      print('ERROR RESETTING PASSWORD: ${e.toString()}');
      emit(state.copyWith(status: AuthStatus.failed, errorMessage: e.toString()));
    }
  }

  Future<void> _updatePasswordEvent(
      UpdatePasswordEvent event,
      Emitter<AuthState> emit,
      ) async {
    emit(state.copyWith(status: AuthStatus.passwordUpdating));

    if(event.newPassword != event.confirmNewPassword){

      emit(state.copyWith(status: AuthStatus.passwordsDoNotMatch));
    } else {
      try {
        final userId = await _getUserIDFromPreferences();
        final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: event.email ?? '',
          password: event.oldPassword,
        );

        print("LOGIN SUCCESS");

        // Validate old password
        if (userCredential.user == null) {
          throw 'Incorrect old password';
        }

        // Confirm new password
        if (event.newPassword.length < 6) {
          throw 'New password must be at least 6 characters long';
        }

        // Update password in Firebase
        await userCredential.user!.updatePassword(event.newPassword);

        // If successful, emit passwordUpdated state
        emit(state.copyWith(status: AuthStatus.passwordUpdated, errorMessage: ''));
      } catch (e) {
        // If update fails, emit passwordUpdateFailed state
        emit(state.copyWith(
          status: AuthStatus.passwordUpdateFailed,
          errorMessage: 'Failed to update password: $e',
        ));
      }
    }


  }






}


Future<void> saveUserDataInPreferences(String userId, String role) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString(STR_USER_ID, userId);
  await prefs.setString(STR_ROLE, role);
}

Future<void> clearUserData() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.clear(); // Clear all data in shared preferences
}

Future<String> _getUserIDFromPreferences() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString(STR_USER_ID) ?? ''; // Return user ID from SharedPreferences
}
