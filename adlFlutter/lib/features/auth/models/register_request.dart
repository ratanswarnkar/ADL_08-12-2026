// class RegisterRequest {
//   final String username;
//   final String email;
//   final String name;
//   final String? phone;
//   final String gender;
//   final String dob; // Format: "1999-05-15"
//   final String avatarUrl;
//   final List<int> interestedIn;
//   final String contentLanguage;
//   final String? fcmToken;
//   final int? countryId;
//   final Map<String, dynamic>? locationData;
//
//   RegisterRequest({
//     required this.username,
//     required this.email,
//     required this.name,
//     this.phone,
//     required this.gender,
//     required this.dob,
//     required this.avatarUrl,
//     required this.interestedIn,
//     required this.contentLanguage,
//     this.fcmToken,
//     this.countryId,
//     this.locationData,
//   });
//
//   Map<String, dynamic> toJson() {
//     return {
//       'username': username,
//       'email': email,
//       'name': name,
//       if (phone != null && phone!.isNotEmpty) 'phone': phone,
//       'gender': gender,
//       'dob': dob,
//       'avatar_url': avatarUrl,
//       'interested_in': interestedIn,
//       'content_language': contentLanguage,
//       if (fcmToken != null && fcmToken!.isNotEmpty) 'fcm_token': fcmToken,
//       // if (countryId != null) 'country_id': countryId,
//       // if (locationData != null && locationData!.isNotEmpty)
//       'location_data': locationData,
//     };
//   }
//
//   RegisterRequest copyWith({
//     String? username,
//     String? email,
//     String? name,
//     String? phone,
//     String? gender,
//     String? dob,
//     String? avatarUrl,
//     List<int>? interestedIn,
//     String? contentLanguage,
//     String? fcmToken,
//     int? countryId,
//     Map<String, dynamic>? locationData,
//   }) {
//     return RegisterRequest(
//       username: username ?? this.username,
//       email: email ?? this.email,
//       name: name ?? this.name,
//       phone: phone ?? this.phone,
//       gender: gender ?? this.gender,
//       dob: dob ?? this.dob,
//       avatarUrl: avatarUrl ?? this.avatarUrl,
//       interestedIn: interestedIn ?? this.interestedIn,
//       contentLanguage: contentLanguage ?? this.contentLanguage,
//       fcmToken: fcmToken ?? this.fcmToken,
//       countryId: countryId ?? this.countryId,
//       locationData: locationData ?? this.locationData,
//     );
//   }
// }
//
class RegisterRequest {
  final String username;
  final String email;
  final String name;
  final String? phone;
  final String? password;
  final String gender;
  final String dob;
  final String avatarUrl;
  final List<int> interestedIn;
  final String contentLanguage;
  final String? fcmToken;
  final int? countryId;
  final Map<String, dynamic>? locationData;

  RegisterRequest({
    required this.username,
    required this.email,
    required this.name,
    this.phone,
    this.password,
    required this.gender,
    required this.dob,
    required this.avatarUrl,
    required this.interestedIn,
    required this.contentLanguage,
    this.fcmToken,
    this.countryId,
    this.locationData,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'name': name,
      if (phone != null && phone!.isNotEmpty) 'phone': phone,
      if (password != null && password!.isNotEmpty) 'password': password,
      'gender': gender,
      'dob': dob,
      'avatar_url': avatarUrl,
      'interested_in': interestedIn,
      'content_language': contentLanguage,
      if (fcmToken != null && fcmToken!.isNotEmpty) 'fcm_token': fcmToken,
      'location_data': locationData,
    };
  }

  RegisterRequest copyWith({
    String? username,
    String? email,
    String? name,
    String? phone,
    String? password,
    String? gender,
    String? dob,
    String? avatarUrl,
    List<int>? interestedIn,
    String? contentLanguage,
    String? fcmToken,
    int? countryId,
    Map<String, dynamic>? locationData,
  }) {
    return RegisterRequest(
      username: username ?? this.username,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      interestedIn: interestedIn ?? this.interestedIn,
      contentLanguage: contentLanguage ?? this.contentLanguage,
      fcmToken: fcmToken ?? this.fcmToken,
      countryId: countryId ?? this.countryId,
      locationData: locationData ?? this.locationData,
    );
  }
}
