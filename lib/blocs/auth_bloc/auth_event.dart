part of 'auth_bloc.dart';

abstract class AuthEvent {
  const AuthEvent();
}


class AdminRegisterEvent extends AuthEvent {}

class EmailFieldTextChangedEvent extends AuthEvent{
  final String emailValue;


  EmailFieldTextChangedEvent(this.emailValue);

}

class PasswordFieldTextChangedEvent extends AuthEvent{
  final String passwordValue;


  PasswordFieldTextChangedEvent(this.passwordValue);

}

class CnicFieldTextChangedEvent extends AuthEvent{
  final String cnicValue;


  CnicFieldTextChangedEvent(this.cnicValue);

}

class TogglePasswordVisibilityEvent extends AuthEvent{}


class RegisterAdminEvent extends AuthEvent{

  final String email, password, name, position, designation, department;

  RegisterAdminEvent({
    required this.email,
    required this.password,
    required this.name,
    required this.position,
    required this.designation,
    required this.department,
  });


}

class RegisterTeacherEvent extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String designation;
  final String course;
  final String employeeId;

  RegisterTeacherEvent({
    required this.name,
    required this.email,
    required this.password,
    required this.designation,
    required this.course,
    required this.employeeId,
  });

  @override
  List<Object?> get props => [name, email, password, designation, course, employeeId];
}

class RegisterStudentEvent extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String rollNumber;
  final String semester;
  final String department;

  RegisterStudentEvent({
    required this.name,
    required this.email,
    required this.password,
    required this.rollNumber,
    required this.semester,
    required this.department,
  });

  @override
  List<Object?> get props => [name, email, password, rollNumber, semester, department];
}

class RegisterVoterEvent extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String cnic;
  final String userId;

  RegisterVoterEvent({
    required this.name,
    required this.email,
    required this.password,
    required this.cnic,
    required this.userId,
  });

  @override
  List<Object?> get props => [name, email, password, cnic, userId];
}







class LoginEvent extends AuthEvent {
  final String email;
  final String password;
  final String role;

  LoginEvent({
    required this.email,
    required this.password,
    required this.role,
});

}


class LoadAdminDataEvent extends AuthEvent {}
class LoadStudentDataEvent extends AuthEvent {}
class LoadTeacherDataEvent extends AuthEvent {}

class ResetPasswordEvent extends AuthEvent {

  final String userEmail;

  ResetPasswordEvent(this.userEmail);

}

class UpdatePasswordEvent extends AuthEvent {
  final String email;
  final String oldPassword;
  final String newPassword;
  final String confirmNewPassword;

  UpdatePasswordEvent({
    required this.email,
    required this.oldPassword,
    required this.newPassword,
    required this.confirmNewPassword
  });
}


class LogoutEvent extends AuthEvent {}

