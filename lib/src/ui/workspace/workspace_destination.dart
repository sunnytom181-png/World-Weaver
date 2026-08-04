enum WorkspaceDestinationId {
  home,
  create,
  simulate,
  communication,
  more,
  simpleLore,
  simpleCast,
  simplePlay,
  immersiveIdentity,
}

WorkspaceDestinationId workspaceDestinationByName(
  Object? raw, {
  WorkspaceDestinationId fallback = WorkspaceDestinationId.home,
}) {
  if (raw is! String) return fallback;
  return WorkspaceDestinationId.values.firstWhere(
    (value) => value.name == raw,
    orElse: () => fallback,
  );
}
