class PartnerApplication {
  const PartnerApplication({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.userFullName,
    required this.bin,
    required this.status,
    required this.rejectionReason,
    required this.createdAt,
    required this.approvedAt,
    required this.approvedByEmail,
  });

  final String id;
  final String userId;
  final String userEmail;
  final String userFullName;
  final String bin;
  final String status;
  final String rejectionReason;
  final DateTime? createdAt;
  final DateTime? approvedAt;
  final String approvedByEmail;

  bool get isPending => status.toUpperCase() == 'PENDING';
  bool get isApproved => status.toUpperCase() == 'APPROVED';
  bool get isRejected => status.toUpperCase() == 'REJECTED';
}
