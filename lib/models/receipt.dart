class Receipt {
  const Receipt({
    required this.id,
    required this.expenseId,
    required this.filePath,
    required this.attachedAt,
  });

  final String id;
  final String expenseId;
  final String filePath;
  final DateTime attachedAt;

  String get fileName => filePath.split(RegExp(r'[/\\]')).last;

  Map<String, dynamic> toJson() => {
    'id': id,
    'expenseId': expenseId,
    'filePath': filePath,
    'attachedAt': attachedAt.toIso8601String(),
  };


}
