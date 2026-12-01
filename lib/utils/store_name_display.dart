/// Store / shop names are shown in CAPITALS everywhere a customer sees one
/// (client, 2 Dec 2026: "BRD SUPER MART" looked right, "Satyam Telecom" did
/// not). Display only, applied where the name is rendered:
///
///   Text(store.name?.toStoreDisplayName() ?? l10n.shopUnknownStore)
///
/// Never feed the result back into anything else: search and matching,
/// cart / order grouping keys, route extras, share text, map labels and every
/// request to the server keep the name exactly as the seller typed it.
extension StoreNameDisplay on String {
  /// The name as a customer sees it. Scripts without letter case
  /// (Devanagari and the like) come back unchanged.
  String toStoreDisplayName() => toUpperCase();
}
