# Polls Spotify and scrobbles it to Rocksky. Navidrome scrobbles there directly:
# it sends no track ids, which multi-scrobbler requires for Rocksky.
{config, ...}: let
  port = "9078";
  dataDir = "/var/lib/multi-scrobbler";
  uid = "65532"; # The image's non-root user.
  url = "https://multi-scrobbler.tempel-goblin.ts.net";
in {
  # ADMIN_SETUP_PW, ROCKSKY_HANDLE, ROCKSKY_APP_PW,
  # SPOTIFY_CLIENT_ID, SPOTIFY_CLIENT_SECRET.
  age.secrets.multi-scrobbler.file = ../secrets/multi-scrobbler.age;

  systemd.tmpfiles.rules = ["d ${dataDir} 0700 ${uid} ${uid} -"];

  virtualisation.oci-containers.containers.multi-scrobbler = {
    image = "foxxmd/multi-scrobbler:0.21.7";
    environment = {
      BASE_URL = url;
      SPOTIFY_ID = "spotify";
      SPOTIFY_REDIRECT_URI = "${url}/callback";
      ROCKSKY_ID = "rocksky";
    };
    environmentFiles = [config.age.secrets.multi-scrobbler.path];
    ports = ["127.0.0.1:${port}:9078"];
    volumes = ["${dataDir}:/config"];
  };
}
