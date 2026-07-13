/// Interface pour les entités pouvant être marquées comme terminées.
abstract interface class Completable {
  bool get isCompleted;
  void markCompleted();
  void markPending();
}
