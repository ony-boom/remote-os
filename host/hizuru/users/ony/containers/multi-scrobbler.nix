# Navidrome scrobbles here over the ListenBrainz protocol and Spotify is polled;
# both are forwarded to Rocksky.
{config, ...}: let
  port = "9078";
  dataDir = "/var/lib/multi-scrobbler";
  uid = "65532"; # The image's non-root user.
  url = "https://multi-scrobbler.tempel-goblin.ts.net";
in {
  # LZE_TOKEN, ADMIN_SETUP_PW, ROCKSKY_HANDLE, ROCKSKY_APP_PW,
  # SPOTIFY_CLIENT_ID, SPOTIFY_CLIENT_SECRET.
  age.secrets.multi-scrobbler.file = ../secrets/multi-scrobbler.age;

  systemd.tmpfiles.rules = ["d ${dataDir} 0700 ${uid} ${uid} -"];

  virtualisation.oci-containers.containers.multi-scrobbler = {
    image = "foxxmd/multi-scrobbler:0.21.7";
    environment = {
      BASE_URL = url;
      LZE_ID = "navidrome";
      SPOTIFY_ID = "spotify";
      SPOTIFY_REDIRECT_URI = "${url}/callback";
      ROCKSKY_ID = "rocksky";
      # Rocksky needs an ISRC, MBID or Spotify id, and Navidrome sends none. The
      # rocksky transform would do, but crashes on null mbArtists (0.21.7).
      MB_PRESETS = "default,sensible,native";
      ROCKSKY_TRANSFORMS = "musicbrainz";
    };
    environmentFiles = [config.age.secrets.multi-scrobbler.path];
    ports = ["127.0.0.1:${port}:9078"];
    volumes = ["${dataDir}:/config"];
  };

  services.navidrome.settings.ListenBrainz.BaseURL = "http://127.0.0.1:${port}/1/";
}
