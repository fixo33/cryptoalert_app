class ChangePasswordDto {
  final String newPassword;

  ChangePasswordDto({required this.newPassword});

  Map<String, dynamic> toJson() => {
        'newPassword': newPassword,
      };
}
