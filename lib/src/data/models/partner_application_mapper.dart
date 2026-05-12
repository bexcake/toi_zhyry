import '../../domain/entities/partner_application.dart';
import 'mapper_utils.dart';

class PartnerApplicationMapper {
  static PartnerApplication fromJson(Map<String, dynamic> json) {
    return PartnerApplication(
      id: readString(json['id']),
      userId: readString(json['userId']),
      userEmail: readString(json['userEmail']),
      userFullName: readString(json['userFullName']),
      bin: readString(json['bin']),
      status: readString(json['status']),
      rejectionReason: readString(json['rejectionReason']),
      createdAt: readDateTime(json['createdAt']),
      approvedAt: readDateTime(json['approvedAt']),
      approvedByEmail: readString(json['approvedByEmail']),
    );
  }
}
