// // lib/core/api/models/otp_models.dart
//
// class SendOtpRequest {
//   final String mobile;
//
//   const SendOtpRequest({required this.mobile});
//
//   Map<String, dynamic> toJson() => {
//     'mobile': mobile,
//   };
//
//   factory SendOtpRequest.fromJson(Map<String, dynamic> json) {
//     return SendOtpRequest(
//       mobile: json['mobile'] as String,
//     );
//   }
//
//   @override
//   String toString() => 'SendOtpRequest(mobile: $mobile)';
// }
//
// class SendOtpResponse {
//   final bool success;
//   final String message;
//   final bool userExists;
//   final bool isVerified;
//   final String mobile;
//   final String purpose;
//
//   const SendOtpResponse({
//     required this.success,
//     required this.message,
//     required this.userExists,
//     required this.isVerified,
//     required this.mobile,
//     required this.purpose,
//   });
//
//   factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
//     return SendOtpResponse(
//       success: json['success'] as bool? ?? false,
//       message: json['message'] as String? ?? '',
//       userExists: json['userExists'] as bool? ?? false,
//       isVerified: json['isVerified'] as bool? ?? false,
//       mobile: json['mobile'] as String? ?? '',
//       purpose: json['purpose'] as String? ?? '',
//     );
//   }
//
//   Map<String, dynamic> toJson() => {
//     'success': success,
//     'message': message,
//     'userExists': userExists,
//     'isVerified': isVerified,
//     'mobile': mobile,
//     'purpose': purpose,
//   };
//
//   @override
//   String toString() {
//     return 'SendOtpResponse(success: $success, message: $message, userExists: $userExists, isVerified: $isVerified, mobile: $mobile, purpose: $purpose)';
//   }
// }
//
// class VerifyOtpRequest {
//   final String mobile;
//   final String otp;
//   final String purpose;
//
//   const VerifyOtpRequest({
//     required this.mobile,
//     required this.otp,
//     required this.purpose,
//   });
//
//   Map<String, dynamic> toJson() => {
//     'mobile': mobile,
//     'otp': otp,
//     'purpose': purpose,
//   };
//
//   factory VerifyOtpRequest.fromJson(Map<String, dynamic> json) {
//     return VerifyOtpRequest(
//       mobile: json['mobile'] as String,
//       otp: json['otp'] as String,
//       purpose: json['purpose'] as String,
//     );
//   }
//
//   @override
//   String toString() => 'VerifyOtpRequest(mobile: $mobile, otp: $otp, purpose: $purpose)';
// }
//
// class UserData {
//   final int id;
//   final String name;
//   final String mobile;
//   final String email;
//   final String gender;
//   final DateTime dob;
//   final String height;
//   final String weight;
//   final String bmi;
//   final bool isVerified;
//   final DateTime createdAt;
//   final DateTime updatedAt;
//
//   const UserData({
//     required this.id,
//     required this.name,
//     required this.mobile,
//     required this.email,
//     required this.gender,
//     required this.dob,
//     required this.height,
//     required this.weight,
//     required this.bmi,
//     required this.isVerified,
//     required this.createdAt,
//     required this.updatedAt,
//   });
//
//   factory UserData.fromJson(Map<String, dynamic> json) {
//     return UserData(
//       id: json['id'] as int? ?? 0,
//       name: json['name'] as String? ?? '',
//       mobile: json['mobile'] as String? ?? '',
//       email: json['email'] as String? ?? '',
//       gender: json['gender'] as String? ?? '',
//       dob: json['dob'] != null ? DateTime.parse(json['dob'] as String) : DateTime.now(),
//       height: json['height']?.toString() ?? '',
//       weight: json['weight']?.toString() ?? '',
//       bmi: json['bmi']?.toString() ?? '',
//       isVerified: json['is_verified'] == 1,
//       createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
//       updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : DateTime.now(),
//     );
//   }
//
//   Map<String, dynamic> toJson() => {
//     'id': id,
//     'name': name,
//     'mobile': mobile,
//     'email': email,
//     'gender': gender,
//     'dob': dob.toIso8601String(),
//     'height': height,
//     'weight': weight,
//     'bmi': bmi,
//     'is_verified': isVerified ? 1 : 0,
//     'created_at': createdAt.toIso8601String(),
//     'updated_at': updatedAt.toIso8601String(),
//   };
//
//   @override
//   String toString() {
//     return 'UserData(id: $id, name: $name, mobile: $mobile, email: $email, gender: $gender, dob: $dob, height: $height, weight: $weight, bmi: $bmi, isVerified: $isVerified, createdAt: $createdAt, updatedAt: $updatedAt)';
//   }
// }
//
// class VerifyOtpResponse {
//   final bool success;
//   final String message;
//   final UserData? user;
//   final bool isLogin;
//   final bool isVerified;
//   final String purpose;
//
//   const VerifyOtpResponse({
//     required this.success,
//     required this.message,
//     this.user,
//     required this.isLogin,
//     required this.isVerified,
//     required this.purpose,
//   });
//
//   factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
//     return VerifyOtpResponse(
//       success: json['success'] as bool? ?? false,
//       message: json['message'] as String? ?? '',
//       user: json['user'] != null ? UserData.fromJson(json['user'] as Map<String, dynamic>) : null,
//       isLogin: json['isLogin'] as bool? ?? false,
//       isVerified: json['isVerified'] as bool? ?? false,
//       purpose: json['purpose'] as String? ?? '',
//     );
//   }
//
//   Map<String, dynamic> toJson() => {
//     'success': success,
//     'message': message,
//     if (user != null) 'user': user!.toJson(),
//     'isLogin': isLogin,
//     'isVerified': isVerified,
//     'purpose': purpose,
//   };
//
//   @override
//   String toString() {
//     return 'VerifyOtpResponse(success: $success, message: $message, user: $user, isLogin: $isLogin, isVerified: $isVerified, purpose: $purpose)';
//   }
// }
