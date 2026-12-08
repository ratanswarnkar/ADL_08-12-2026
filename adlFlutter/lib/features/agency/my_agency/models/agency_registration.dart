import '../../../../core/utils/app_validations.dart';

class AgencyRegistration {
  final String agencyName;
  final String whatsappContact;
  final String agencyEmail;
  final String payMode;
  final String? ownerId;

  AgencyRegistration({
    required this.agencyName,
    required this.whatsappContact,
    required this.agencyEmail,
    required this.payMode,
    this.ownerId,
  });

  AgencyRegistration copyWith({
    String? agencyName,
    String? whatsappContact,
    String? agencyEmail,
    String? payMode,
    String? ownerId,
  }) {
    return AgencyRegistration(
      agencyName: agencyName ?? this.agencyName,
      whatsappContact: whatsappContact ?? this.whatsappContact,
      agencyEmail: agencyEmail ?? this.agencyEmail,
      payMode: payMode ?? this.payMode,
      ownerId: ownerId ?? this.ownerId,
    );
  }

  bool get isValid =>
      agencyName.trim().isNotEmpty &&
      payMode.trim().isNotEmpty &&
      phoneValidationError == null &&
      emailValidationError == null;

  String? get phoneValidationError =>
      AppValidations.validateAgencyContactPhone(whatsappContact);

  String? get emailValidationError =>
      AppValidations.validateEmail(agencyEmail);

  Map<String, dynamic> toJson() {
    return {
      'agency_name': agencyName.trim(),
      'agency_contact_whatsapp': whatsappContact.trim(),
      'agency_email': agencyEmail.trim(),
      'pay_mode': payMode.trim(),
      if (ownerId != null && ownerId!.trim().isNotEmpty)
        'owner_id': ownerId!.trim(),
    };
  }

  @override
  String toString() {
    return 'AgencyRegistration(agencyName: $agencyName, whatsappContact: $whatsappContact, agencyEmail: $agencyEmail, payMode: $payMode, ownerId: $ownerId)';
  }
}
