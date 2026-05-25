
class DashboardSummaryModel {
  final String username;
  final String email;
  final int totalBalance;
  final double totalWeight;

  const DashboardSummaryModel({
    required this.username,
    required this.email,
    required this.totalBalance,
    required this.totalWeight,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      totalBalance: json['total_balance'] ?? 0,

      totalWeight: (json['total_weight'] as num? ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'total_balance': totalBalance,
      'total_weight': totalWeight,
    };
  }
}