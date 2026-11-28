class ChangeRoleRequestModel {
  final int userId;
  final String newRole;

  ChangeRoleRequestModel({
    required this.userId,
    required this.newRole
  });

  Map<String, dynamic> toJson(){
    return {
      'userId': userId,
      'newRole': newRole,
    };
  }
}