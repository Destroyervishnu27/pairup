import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/constants.dart';

/// How complete a profile is, from 0 to 100, for the ring on My profile.
///
/// The required parts (two photos, three interests) carry the most weight;
/// the optional ones fill in the rest.
int profileCompletion(AppUser user) {
  var score = 0;
  if (user.photos.length >= AppRules.minPhotos) score += 25;
  if (user.photos.length >= 4) score += 10;
  if (user.interests.length >= AppRules.minInterests) score += 20;
  if (user.bio.trim().isNotEmpty) score += 20;
  if ((user.job ?? '').trim().isNotEmpty) score += 10;
  if ((user.city ?? '').trim().isNotEmpty) score += 10;
  if (user.isVerified) score += 5;
  return score;
}
