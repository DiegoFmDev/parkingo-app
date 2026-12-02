class RegisterRequest {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String ci;
  final String roleName;
  final String? gender;
  final String? birthDate;
  final String? phone;
  final bool acceptedTerms;

  RegisterRequest({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.ci,
    required this.roleName,
    this.gender,
    this.birthDate,
    this.phone,
    required this.acceptedTerms
  });

  Map<String, dynamic> toJson() {
    return{
      'email': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      'ci': ci,
      'roleName': roleName,
      if (gender != null) 'gender': gender,
      if (birthDate != null) 'birthDate': birthDate,
      if (phone != null) 'phone': phone,
      'acceptedTerms': acceptedTerms,
    };
  }
}