/// Document id of the match between two users: both uids sorted and joined with `_`.
///
/// The id is the same whichever user is passed first, so a duplicate match can
/// never exist. Must stay in sync with `matchIdFor` in `firebase/functions`.
String matchIdFor(String uidA, String uidB) {
  assert(uidA != uidB, 'A user cannot match with themselves');
  return uidA.compareTo(uidB) <= 0 ? '${uidA}_$uidB' : '${uidB}_$uidA';
}

/// Document id of a block: `blockerUid_blockedUid` (direction matters).
String blockIdFor({required String blockerId, required String blockedId}) =>
    '${blockerId}_$blockedId';
