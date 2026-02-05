class CompanyProfileModel {
  final String companyName;
  final String proprietorName;
  final String bankName;
  final String accountName;
  final String accountNumber;
  final String ifsc;
  final String branch;
  final String phoneNumber;
  final String emailId;

  CompanyProfileModel({
    required this.companyName,
    required this.proprietorName,
    required this.bankName,
    required this.accountName,
    required this.accountNumber,
    required this.ifsc,
    required this.branch,
    required this.phoneNumber,
    required this.emailId,
  });

  // Default Factory
  factory CompanyProfileModel.defaultProfile() {
    return CompanyProfileModel(
      companyName: "ELECTRICALROOT",
      proprietorName: "SYAMLAL T S",
      bankName: "FEDERAL BANK",
      accountName: "ELECTRICALROOT",
      accountNumber: "15380200003055",
      ifsc: "FDRL0001538",
      branch: "PALA",
      phoneNumber: "9747551068",
      emailId: "syamlalts@gmail.com",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'companyName': companyName,
      'proprietorName': proprietorName,
      'bankName': bankName,
      'accountName': accountName,
      'accountNumber': accountNumber,
      'ifsc': ifsc,
      'branch': branch,
      'phoneNumber': phoneNumber,
      'emailId': emailId,
    };
  }

  factory CompanyProfileModel.fromJson(Map<String, dynamic> json) {
    return CompanyProfileModel(
      companyName: json['companyName'] ?? "ELECTRICALROOT",
      proprietorName: json['proprietorName'] ?? "SYAMLAL T S",
      bankName: json['bankName'] ?? "",
      accountName: json['accountName'] ?? "",
      accountNumber: json['accountNumber'] ?? "",
      ifsc: json['ifsc'] ?? "",
      branch: json['branch'] ?? "",
      phoneNumber: (json['phoneNumber'] == null || json['phoneNumber'].toString().isEmpty) 
          ? "9747551068" 
          : json['phoneNumber'],
      emailId: (json['emailId'] == null || json['emailId'].toString().isEmpty) 
          ? "syamlalts@gmail.com" 
          : json['emailId'],
    );
  }

  CompanyProfileModel copyWith({
    String? companyName,
    String? proprietorName,
    String? bankName,
    String? accountName,
    String? accountNumber,
    String? ifsc,
    String? branch,
    String? phoneNumber,
    String? emailId,
  }) {
    return CompanyProfileModel(
      companyName: companyName ?? this.companyName,
      proprietorName: proprietorName ?? this.proprietorName,
      bankName: bankName ?? this.bankName,
      accountName: accountName ?? this.accountName,
      accountNumber: accountNumber ?? this.accountNumber,
      ifsc: ifsc ?? this.ifsc,
      branch: branch ?? this.branch,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      emailId: emailId ?? this.emailId,
    );
  }
}
