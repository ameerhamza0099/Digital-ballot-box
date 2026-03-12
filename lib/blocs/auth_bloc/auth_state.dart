part of 'auth_bloc.dart';


enum AuthStatus {
  initial,
  inValidEmail,
  validEmail,
  inValidPassword,
  validPassword,
  inValidCnic,
  validCnic,
  visiblePassword,
  hiddenPassword,
  valid,
  loading,
  failed,
  success,
  error,
  adminRegistering,
  adminRegistered,
  voterRegistering,
  voterRegistered,
  teacherRegistering,
  teacherRegistered,
  loadingLogin,
  loginSuccess,
  loginFailed,
  loggedOut,
  loadingAdminData,
  adminDataLoaded,
  loadingStudentData,
  studentDataLoaded,
  loadingTeacherData,
  teacherDataLoaded,
  resettingPassword,
  passwordResetInstructionsSent,
  noUser,
  passwordUpdating,
  passwordUpdated,
  passwordUpdateFailed,
  passwordsDoNotMatch,


}

enum UserRole {
  defaultUser,
  admin,
  student,
  teacher
}


enum PasswordVisibility {
  visible,
  hidden
}


@immutable
class AuthState extends Equatable {

  final AuthStatus status;
  final String emailInvalidText;
  final String passwordInvalidText;
  final String cnicInvalidText;
  final PasswordVisibility passwordVisibility;
  final String role;

  final bool isValidEmail;
  final bool isValidPassword;
  final bool isValidCnic;
  final String errorMessage;






  AuthState({
    this.status =AuthStatus.initial,
    this.emailInvalidText='',
    this.passwordInvalidText='',
    this.cnicInvalidText = '',
    this.passwordVisibility = PasswordVisibility.hidden,
    this.role = '',

    this.isValidEmail=false,
    this.isValidPassword=false,
    this.isValidCnic = false,
    this.errorMessage = '',

});

  @override
  List<Object?> get props => [
    status,
    emailInvalidText,
    passwordInvalidText,
    cnicInvalidText,
    passwordVisibility,
    role,
    isValidEmail,
    isValidPassword,
    isValidCnic,
    errorMessage,


  ];

  AuthState copyWith ({
    AuthStatus? status,
     String? emailInvalidText,
     String? passwordInvalidText,
    cnicInvalidText,
     PasswordVisibility? passwordVisibility,
    String? role,
     bool? isValidEmail,
     bool? isValidPassword,
    isValidCnic,
    String? errorMessage,



}) {
    return AuthState(
      status: status ?? this.status,
      emailInvalidText: emailInvalidText ?? this.emailInvalidText,
      passwordInvalidText: passwordInvalidText ?? this.passwordInvalidText,
      cnicInvalidText: cnicInvalidText ?? this.cnicInvalidText,
      passwordVisibility: passwordVisibility ?? this.passwordVisibility,
      role: role ?? this.role,
      isValidEmail: isValidEmail ?? this.isValidEmail,
      isValidPassword: isValidPassword ?? this.isValidPassword,
      isValidCnic: isValidCnic ?? this.isValidCnic,
      errorMessage: errorMessage ?? this.errorMessage,


    );
  }

}


