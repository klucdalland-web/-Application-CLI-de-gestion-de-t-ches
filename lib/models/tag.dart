import 'package:dart1/interfaces/identifiable.dart';

/// Étiquette de catégorisation, distincte de la hiérarchie Task.
class Tag implements Identifiable {
  @override
  final String id;
  final String name;

  const Tag({required this.id, required this.name});
}
