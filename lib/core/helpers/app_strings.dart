class AppStrings {
  static const String enjoyListeningToMusic = "Enjoy Listening To Music";
  static const String immerseYourself =
      "Immerse yourself in the world\nof music. Discover new tracks, create\npersonal playlists, and find the perfect rhythm for every moment of your day.";
  static const String getStarted = "Get started";
  static const String chooseMode = "Choose Mode";
  static const String continueText = "Continue";
  static const String lightMode = "Light Mode";
  static const String darkMode = "Dark Mode";
  static const String spotifyIsProprietary =
      "Spotify is a proprietary Swedish audio\nstreaming and media services provider";

  static const String fontFamily = "satoshi";

  static const String register = "Register";
  static const String signIn = "Sign in";

  static const String ifYouNeedAnySupport = "If You Need Any Support";
  static const String clickHere = " Click Here";
  static const String recoveryPassword = "Recovery Password";
  static const String or = "Or";

  static const String password = "Password";
  static const String notAMember = "Not A Member ?";
  static const String registerNow = " Register Now";

  static const String fullName = "Full Name";
  static const String enterEmail = "Enter Email";
  static const String createAccount = "Create Account";
  static const String doYouHaveAnAccount = "Do You Have An Account? ";

  static const String someThingWrong =
      "Something went wrong. Please try again.";
  static const String ok = "OK";

  // Validation
  static const String fullNameRequired = "Please enter your full name";
  static const String emailRequired = "Please enter your email";
  static const String invalidEmail = "Please enter a valid email address";
  static const String passwordRequired = "Please enter your password";
  static const String passwordTooShort =
      "Password must be at least 6 characters";

  // Auth errors
  static const String invalidCredentials = "Incorrect email or password.";
  static const String emailAlreadyInUse =
      "An account already exists for this email. Try signing in instead.";
  static const String weakPassword =
      "This password is too weak. Please choose a stronger one.";
  static const String userDisabled = "This account has been disabled.";
  static const String tooManyRequests =
      "Too many attempts. Please wait a moment and try again.";
  static const String signInMethodDisabled =
      "This sign-in method isn't enabled yet.";
  static const String accountExistsWithDifferentCredential =
      "An account already exists with this email using a different sign-in method.";
  static const String googleSignInFailed =
      "Google sign-in failed. Please try again.";
  static const String signInCancelled = "Sign-in was cancelled.";
  static const String noInternetConnection =
      "No internet connection. Please check your network and try again.";
  static const String permissionDenied =
      "You don't have permission to do this.";
  static const String emailNotVerified =
      "Please verify your email before signing in.";

  // Email verification
  static const String verifyYourEmail = "Verify Your Email";
  static String verificationEmailSent(String email) =>
      "We've sent a verification link to $email.\nPlease verify your email, then sign in.";
  static const String goToSignIn = "Go To Sign In";
  static const String emailNotVerifiedTitle = "Email Not Verified";
  static String emailNotVerifiedMessage(String email) =>
      "$email hasn't been verified yet. Open the link we sent you (check your spam folder too), then sign in again.";
  static const String resendEmail = "Resend Email";
  static String verificationEmailResent(String email) =>
      "A new verification link was sent to $email.";

  // Social sign-in
  static const String continueWithGoogle = "Continue with Google";
  static const String continueWithApple = "Continue with Apple";
  static const String comingSoon = "Coming Soon";
  static const String appleSignInComingSoon =
      "Sign in with Apple isn't available yet.\nPlease continue with Google or your email for now.";

  static const String signOut = "Sign Out";
  static const String retry = "Retry";

  // Catalog errors
  static const String couldNotLoadSongs =
      "Couldn't load songs. Please try again.";
  static const String couldNotPlaySong = "Couldn't play this song.";
  static const String couldNotSaveFavorites = "Couldn't update your likes.";

  // Home
  static const String news = "News";
  static const String video = "Video";
  static const String artists = "Artists";
  static const String podcasts = "Podcasts";
  static const String playlist = "Playlist";
  static const String seeMore = "See More";
  static const String seeLess = "See Less";
  static const String newAlbum = "New Album";
  static const String featuredAlbumTitle = "Happier Than\nEver";
  static const String featuredArtist = "Billie Eilish";
  static const String tabComingSoon = "Coming soon to this tab.";
  static const String switchToDarkMode = "Dark Mode";
  static const String switchToLightMode = "Light Mode";

  // Player & lyrics
  static const String nowPlaying = "Now playing";
  static const String lyrics = "Lyrics";
  static const String couldNotLoadLyrics = "Lyrics aren't available.";
  static const String previewNote = "30-second preview";

  // Artist
  static const String albums = "Albums";
  static const String songs = "Songs";
  static const String playAll = "Play All";
  static const String shufflePlay = "Shuffle Play";
  static String artistStats(int albums, int tracks) =>
      "$albums Albums , $tracks Tracks";
  static String artistBio(String name, String genre) =>
      "$name is a $genre artist. Listen to their latest albums and most popular songs, and add your favorites to your likes.";

  // Song options
  static const String addToFavorites = "Add to Likes";
  static const String removeFromFavorites = "Remove from Likes";
  static const String goToArtist = "Go to Artist";

  // Discover
  static const String discover = "Discover";
  static const String searchHint = "Search songs or artists";
  static const String searchPrompt = "Find your next favorite song.";
  static const String noResults = "No songs found.";

  // Favorites
  static const String likedSongs = "Liked Songs";
  static const String noLikedSongs =
      "Songs you like will show up here.\nTap the heart on any song.";

  // Profile
  static const String profile = "Profile";
  static const String followers = "Followers";
  static const String following = "Following";
  static const String publicPlaylists = "PUBLIC PLAYLISTS";
}
