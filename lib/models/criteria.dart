class Criteria {
  final String name;
  final double weight;
  final String type; // 'benefit' atau 'cost'

  Criteria({
    required this.name,
    required this.weight,
    required this.type,
  });

  bool get isBenefit => type.toLowerCase() == 'benefit';
}
