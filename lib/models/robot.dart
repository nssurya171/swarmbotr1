class Robot {
  final int id;
  final List<int> position;
  final String targetId;
  final List<List<int>> path;

  Robot({
    required this.id,
    required this.position,
    required this.targetId,
    required this.path,
  });

  @override
  String toString() => 'Robot(id: $id, position: $position, targetId: $targetId, path: $path)';
}