/// Editorial picks for Home, as iTunes track ids. Loading them with a single
/// lookup keeps Home to one request per section (iTunes rate-limits search
/// to about 20 calls per minute). Swap ids freely: find them with
/// `https://itunes.apple.com/search?term=song+artist&entity=song`
class CuratedSongs {
  static const List<String> news = [
    '1450695739', // bad guy - Billie Eilish
    '1406109863', // God's Plan - Drake
    '1538003843', // Levitating - Dua Lipa
    '1674691586', // Flowers - Miley Cyrus
    '1649434293', // Anti-Hero - Taylor Swift
    '1739659140', // LUNCH - Billie Eilish
  ];

  static const List<String> playlist = [
    '1615585008', // As It Was - Harry Styles
    '1641779922', // GOD DID - DJ Khaled
    '1638814933', // Super Freaky Girl - Nicki Minaj
    '6788150545', // Bad Habit - Steve Lacy
    '1577637152', // Kiss Me More - Doja Cat
    '1564530710', // Happier Than Ever - Billie Eilish
  ];

  /// Shown in the green "New Album" banner.
  static const String featured = '1564530710'; // Happier Than Ever
}
