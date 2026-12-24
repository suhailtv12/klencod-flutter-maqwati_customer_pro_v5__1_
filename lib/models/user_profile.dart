class WalletTransaction {
  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final bool isCredit;
  final DateTime date;

  const WalletTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isCredit,
    required this.date,
  });
}

class SavedAddress {
  final String id;
  final String label;
  final String city;
  final String district;
  final String details;
  bool isDefault;

  SavedAddress({
    required this.id,
    required this.label,
    required this.city,
    required this.district,
    required this.details,
    this.isDefault = false,
  });
}

class UserProfile {
  final String name;
  final String phone;
  final bool isVerified;
  double walletBalance;
  int loyaltyPoints;

  UserProfile({
    required this.name,
    required this.phone,
    this.isVerified = true,
    required this.walletBalance,
    required this.loyaltyPoints,
  });
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String timeAgo;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    this.isRead = false,
  });
}
