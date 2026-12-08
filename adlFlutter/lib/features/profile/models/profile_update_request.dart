class ProfileUpdateRequest {
  ProfileUpdateRequest({
    required this.userId,
    this.username,
    this.email,
    this.name,
    this.phone,
    this.gender,
    this.dob,
    this.avatarUrl,
    this.interestedIn,
    this.education,
    this.educationName,
    this.school,
    this.schoolName,
    this.occupation,
    this.occupationName,
    this.spokenLanguage,
    this.spokenLanguageNames,
    this.aboutMe,
    this.question,
    this.answers,
    this.verifyAudio,
  });

  final int userId;
  final String? username;
  final String? email;
  final String? name;
  final String? phone;
  final String? gender;
  final DateTime? dob;
  final String? avatarUrl;
  final List<int>? interestedIn;
  final int? education;
  final String? educationName;
  final int? school;
  final String? schoolName;
  final int? occupation;
  final String? occupationName;
  final List<int>? spokenLanguage;
  final List<String>? spokenLanguageNames;
  final String? aboutMe;
  final int? question;
  final List<String>? answers;
  final String? verifyAudio;

  Map<String, dynamic> toJson() {
    return {
      if (username != null) 'username': username,
      if (email != null) 'email': email,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (gender != null) 'gender': gender,
      if (dob != null) 'dob': dob!.toIso8601String(),
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (interestedIn != null) 'interested_in': interestedIn,
      if (education != null) 'education': education,
      if (school != null) 'school': school,
      if (occupation != null) 'occupation': occupation,
      if (spokenLanguage != null) 'spoken_language': spokenLanguage,
      if (aboutMe != null) 'about_me': aboutMe,
      if (question != null) 'question': question,
      if (answers != null) 'answers': answers,
      if (verifyAudio != null) 'verify_audio': verifyAudio,
    };
  }
}

